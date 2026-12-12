{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_detection_end(detection_delay) %}
    {% if not detection_delay %}
        {% do return(gannet.get_run_started_at().replace(microsecond=0)) %}
    {% endif %}

    {%- set kwargs = {detection_delay.period + "s": detection_delay.count} %}
    {%- set detection_end = gannet.get_run_started_at().replace(
        microsecond=0
    ) - modules.datetime.timedelta(**kwargs) %}
    {% do return(detection_end) %}
{% endmacro %}

{% macro get_trunc_min_bucket_start_expr(detection_end, metric_properties, days_back) %}
    {%- set untruncated_min = (
        detection_end - modules.datetime.timedelta(days_back | int)
    ).strftime("%Y-%m-%d 00:00:00") %}
    {%- set trunc_min_bucket_start_expr = gannet.gn_date_trunc(
        metric_properties.time_bucket.period,
        gannet.gn_cast_as_timestamp(
            gannet.gn_quote(untruncated_min)
        ),
    ) %}
    {{ return(trunc_min_bucket_start_expr) }}
{% endmacro %}

{# The end of the bucket that contains detection_end, i.e. the bucket that is still in progress.
   min_bucket_start_expr must be aligned to the time bucket (see get_trunc_min_bucket_start_expr). #}
{% macro get_current_bucket_end_expr(
    detection_end_expr, min_bucket_start_expr, time_bucket
) %}
    {%- set time_bucket = gannet.get_datediff_time_bucket(time_bucket) -%}
    {%- set periods_until_current_bucket_end -%}
        (floor({{ gannet.gn_datediff(min_bucket_start_expr, detection_end_expr, time_bucket.period) }} / {{ time_bucket.count }}) + 1) * {{ time_bucket.count }}
    {%- endset -%}
    {# gn_timeadd returns a date for week/month on some adapters (e.g. BigQuery), so cast back #}
    {{
        return(
            gannet.gn_cast_as_timestamp(
                gannet.gn_timeadd(
                    time_bucket.period,
                    gannet.gn_cast_as_int(periods_until_current_bucket_end),
                    min_bucket_start_expr,
                )
            )
        )
    }}
{% endmacro %}

{# This macro cant be used without truncating to full buckets #}
{% macro get_backfill_bucket_start(detection_end, backfill_days) %}
    {% do return(
        (detection_end - modules.datetime.timedelta(backfill_days)).strftime(
            "%Y-%m-%d 00:00:00"
        )
    ) %}
{% endmacro %}


{% macro get_metric_buckets_min_and_max(
    model_relation,
    backfill_days,
    days_back,
    detection_delay=none,
    metric_names=none,
    column_name=none,
    metric_properties=none,
    unit_test=false,
    unit_test_relation=none,
    include_current_bucket=false
) %}

    {%- set detection_end = gannet.get_detection_end(detection_delay) %}
    {%- set detection_end_expr = gannet.gn_cast_as_timestamp(
        gannet.gn_datetime_to_sql(detection_end)
    ) %}
    {%- set trunc_min_bucket_start_expr = gannet.get_trunc_min_bucket_start_expr(
        detection_end, metric_properties, days_back
    ) %}
    {# By default only complete buckets are monitored. With include_current_bucket,
       the bucket that is still in progress is monitored as well. #}
    {%- if include_current_bucket %}
        {%- set buckets_end_expr = gannet.get_current_bucket_end_expr(
            detection_end_expr,
            trunc_min_bucket_start_expr,
            metric_properties.time_bucket,
        ) %}
    {%- else %} {%- set buckets_end_expr = detection_end_expr %}
    {%- endif %}
    {%- set backfill_bucket_start = gannet.get_start_bucket_in_data(
        gannet.gn_cast_as_timestamp(
            gannet.gn_datetime_to_sql(
                gannet.get_backfill_bucket_start(
                    detection_end, backfill_days
                )
            )
        ),
        trunc_min_bucket_start_expr,
        metric_properties.time_bucket,
    ) %}
    {%- set datediff_time_bucket = gannet.get_datediff_time_bucket(
        metric_properties.time_bucket
    ) %}
    {%- set full_table_name = gannet.relation_to_full_name(model_relation) %}
    {%- set force_metrics_backfill = gannet.get_config_var(
        "force_metrics_backfill"
    ) %}

    {%- if metric_names %}
        {%- set metric_names_tuple = gannet.strings_list_to_tuple(metric_names) %}
    {%- endif %}

    {%- if unit_test %}
        {%- set data_monitoring_metrics_relation = dbt.load_relation(
            unit_test_relation
        ) %}
    {%- else %}
        {%- set data_monitoring_metrics_relation = (
            gannet.get_gannet_relation("data_monitoring_metrics")
        ) %}
    {%- endif %}
    {%- set regular_bucket_times_query %}
        with bucket_times as (
            select
            {{ trunc_min_bucket_start_expr }} as days_back_start
           , {{ detection_end_expr }} as detection_end
        ),
        full_buckets_calc as (
            select *,
                (floor({{ gannet.gn_datediff('days_back_start', 'detection_end', datediff_time_bucket.period) }} / {{ datediff_time_bucket.count }}){% if include_current_bucket %} + 1{% endif %}) * {{ datediff_time_bucket.count }} as periods_until_max
            from bucket_times
        )
        select
             days_back_start as min_bucket_start,
             {{ gannet.gn_timeadd(datediff_time_bucket.period, 'periods_until_max', 'days_back_start') }} {# Add full buckets to last_max_bucket_end #}
        as max_bucket_end
        from full_buckets_calc
    {%- endset %}

    {%- set incremental_bucket_times_query %}
        with all_buckets as (
            select gn_bucket_start as bucket_start, gn_bucket_end as bucket_end
            from ({{ gannet.complete_buckets_cte(metric_properties, trunc_min_bucket_start_expr, buckets_end_expr) }}) results
            where gn_bucket_start >= {{ trunc_min_bucket_start_expr }}
            and gn_bucket_end <= {{ buckets_end_expr }}
        ),
        buckets_with_existing_metrics as (
            select distinct bucket_start, bucket_end
            from {{ data_monitoring_metrics_relation }}
            where bucket_start >= {{ trunc_min_bucket_start_expr }}
            {# The current bucket is never treated as cached, so it is recalculated on every run #}
            and bucket_end <= {{ detection_end_expr }}
            {# With include_current_bucket, only metrics calculated after their bucket ended are complete.
               A metric of the bucket that was still in progress is recalculated once it ends. #}
            {%- if include_current_bucket %}
            and {{ gannet.gn_cast_as_timestamp('updated_at') }} >= {{ gannet.gn_cast_as_timestamp('bucket_end') }}
            {%- endif %}
            and upper(full_table_name) = upper('{{ full_table_name }}')
            and metric_properties = {{ gannet.dict_to_quoted_json(metric_properties) }}
            {%- if metric_names %}
            and metric_name in {{ metric_names_tuple }}
            {%- endif %}
            {%- if column_name %}
            and upper(column_name) = upper('{{ column_name }}')
            {%- endif %}
        ),
        missing_bucket_starts as (
            select all_buckets.bucket_start
            from all_buckets
            left outer join buckets_with_existing_metrics existing on (
                existing.bucket_start = all_buckets.bucket_start and
                existing.bucket_end = all_buckets.bucket_end
            )
            where existing.bucket_start is NULL
        ),
        min_bucket_start_candidates as (
            select bucket_start from missing_bucket_starts
            union all
            select {{ backfill_bucket_start }} as bucket_start
        )
        select
            min(bucket_start) as min_bucket_start,
            {{ buckets_end_expr }} as max_bucket_end
        from min_bucket_start_candidates
    {% endset %}

    {# We assume we should also cosider sources as incremental #}
    {% if force_metrics_backfill or not (
        gannet.is_incremental_model(
            gannet.get_model_graph_node(model_relation),
            source_included=true,
        )
        or unit_test
    ) %}

        {%- set buckets = gannet.agate_to_dicts(
            gannet.run_query(regular_bucket_times_query)
        )[0] %}
    {%- else %}
        {%- set buckets = gannet.agate_to_dicts(
            gannet.run_query(incremental_bucket_times_query)
        )[0] %}
    {% endif %}
    {%- if buckets %}
        {%- set min_bucket_start = gannet.gn_datetime_to_sql(
            buckets.get("min_bucket_start")
        ) %}
        {%- set max_bucket_end = gannet.gn_datetime_to_sql(
            buckets.get("max_bucket_end")
        ) %}
        {{ return([min_bucket_start, max_bucket_end]) }}
    {%- else %}
        {{
            exceptions.raise_compiler_error(
                "Failed to calc test buckets min and max"
            )
        }}
    {%- endif %}

{% endmacro %}
