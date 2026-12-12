{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro column_monitoring_query(
    monitored_table,
    monitored_table_relation,
    min_bucket_start,
    max_bucket_end,
    days_back,
    column_obj,
    column_metrics,
    metric_properties,
    dimensions
) %}
    {%- set full_table_name_str = gannet.gn_quote(
        gannet.relation_to_full_name(monitored_table_relation)
    ) %}
    {%- set timestamp_column = metric_properties.timestamp_column %}
    {% set prefixed_dimensions = [] %}
    {% for dimension_column in dimensions %}
        {% do prefixed_dimensions.append(
            "dimension_"
            ~ gannet.dimension_monitoring_alias(dimension_column)
        ) %}
    {% endfor %}

    {#- Ask the adapter how to project and reference the monitored column. For an
        ordinary column both are just `column_obj.quoted`; adapters with nested
        STRUCT support project a computed expression under a safe alias and
        reference that alias in the metric aggregates. -#}
    {%- set monitored_column = gannet.monitored_column_projection(column_obj) %}
    {%- set monitored_column_projection = monitored_column.projection %}
    {%- set monitored_column_expr = monitored_column.expression %}

    {% set metric_types = [] %}
    {% set metric_name_to_type = {} %}
    {% for metric in column_metrics %}
        {% do metric_types.append(metric.type) %}
        {% do metric_name_to_type.update({metric.name: metric.type}) %}
    {% endfor %}

    with
        monitored_table as (
            select *
            from {{ monitored_table }}
            {% if metric_properties.where_expression %}
                where {{ metric_properties.where_expression }}
            {% endif %}
        ),

        {% if timestamp_column -%}
            buckets as (
                select gn_bucket_start, gn_bucket_end
                from
                    (
                        {{
                            gannet.complete_buckets_cte(
                                metric_properties, min_bucket_start, max_bucket_end
                            )
                        }}
                    ) results
                where
                    gn_bucket_start
                    >= {{ gannet.gn_cast_as_timestamp(min_bucket_start) }}
                    and gn_bucket_end
                    <= {{ gannet.gn_cast_as_timestamp(max_bucket_end) }}
            ),
            filtered_monitored_table as (
                select
                    {{ monitored_column_projection }},
                    {%- if dimensions -%}
                        {{
                            gannet.select_dimensions_columns(
                                dimensions, "dimension"
                            )
                        }},
                    {%- endif -%}
                    {{
                        gannet.get_start_bucket_in_data(
                            timestamp_column,
                            min_bucket_start,
                            metric_properties.time_bucket,
                        )
                    }} as start_bucket_in_data
                from monitored_table
                where
                    {#- The two fixed dates change no rows, as every bucket lies between them. They are
                        there so that BigQuery can skip partitions: it cannot with the sub-queries. #}
                    {{ gannet.gn_cast_as_timestamp(timestamp_column) }}
                    >= {{ gannet.gn_cast_as_timestamp(min_bucket_start) }}
                    and {{ gannet.gn_cast_as_timestamp(timestamp_column) }}
                    < {{ gannet.gn_cast_as_timestamp(max_bucket_end) }}
                    and {{ gannet.gn_cast_as_timestamp(timestamp_column) }}
                    >= (select min(gn_bucket_start) from buckets)
                    and {{ gannet.gn_cast_as_timestamp(timestamp_column) }}
                    < (select max(gn_bucket_end) from buckets)
            ),
        {%- else %}
            filtered_monitored_table as (
                select
                    {{ monitored_column_projection }},
                    {%- if dimensions -%}
                        {{
                            gannet.select_dimensions_columns(
                                dimensions, "dimension"
                            )
                        }},
                    {%- endif -%}
                    {{ gannet.null_timestamp() }} as start_bucket_in_data
                from monitored_table
            ),
        {% endif %}

        column_metrics as (

            {%- if column_metrics %}
                {%- set column = monitored_column_expr -%}
                select
                    {%- if timestamp_column %}
                        gn_bucket_start as bucket_start, gn_bucket_end as bucket_end,
                    {%- else %}
                        {{ gannet.null_timestamp() }} as bucket_start,
                        {{
                            gannet.gn_cast_as_timestamp(
                                gannet.gn_quote(
                                    gannet.run_started_at_as_string()
                                )
                            )
                        }} as bucket_end,
                    {%- endif %}
                    {% if dimensions | length > 0 %}
                        {{ gannet.select_dimensions_columns(prefixed_dimensions) }},
                    {% endif %}
                    {%- if "null_count" in metric_types -%}
                        {{ gannet.null_count(column) }}
                    {%- else -%} null
                    {% endif %} as null_count,
                    {%- if "null_percent" in metric_types -%}
                        {{ gannet.null_percent(column) }}
                    {%- else -%} null
                    {% endif %} as null_percent,
                    {%- if "not_null_percent" in metric_types -%}
                        {{ gannet.not_null_percent(column) }}
                    {%- else -%} null
                    {% endif %} as not_null_percent,
                    {%- if "max" in metric_types -%} {{ gannet.max(column) }}
                    {%- else -%} null
                    {% endif %} as {{ gannet.escape_reserved_keywords("max") }},
                    {%- if "min" in metric_types -%} {{ gannet.min(column) }}
                    {%- else -%} null
                    {% endif %} as {{ gannet.escape_reserved_keywords("min") }},
                    {%- if "average" in metric_types -%}
                        {{ gannet.average(column) }}
                    {%- else -%} null
                    {% endif %} as average,
                    {%- if "zero_count" in metric_types -%}
                        {{ gannet.zero_count(column) }}
                    {%- else -%} null
                    {% endif %} as zero_count,
                    {%- if "zero_percent" in metric_types -%}
                        {{ gannet.zero_percent(column) }}
                    {%- else -%} null
                    {% endif %} as zero_percent,
                    {%- if "not_zero_percent" in metric_types -%}
                        {{ gannet.not_zero_percent(column) }}
                    {%- else -%} null
                    {% endif %} as not_zero_percent,
                    {%- if "standard_deviation" in metric_types -%}
                        {{ gannet.standard_deviation(column) }}
                    {%- else -%} null
                    {% endif %} as standard_deviation,
                    {%- if "variance" in metric_types -%}
                        {{ gannet.variance(column) }}
                    {%- else -%} null
                    {% endif %} as variance,
                    {%- if "max_length" in metric_types -%}
                        {{ gannet.max_length(column) }}
                    {%- else -%} null
                    {% endif %} as max_length,
                    {%- if "min_length" in metric_types -%}
                        {{ gannet.min_length(column) }}
                    {%- else -%} null
                    {% endif %} as min_length,
                    {%- if "average_length" in metric_types -%}
                        {{ gannet.average_length(column) }}
                    {%- else -%} null
                    {% endif %} as average_length,
                    {%- if "missing_count" in metric_types -%}
                        {{ gannet.missing_count(column) }}
                    {%- else -%} null
                    {% endif %} as missing_count,
                    {%- if "missing_percent" in metric_types -%}
                        {{ gannet.missing_percent(column) }}
                    {%- else -%} null
                    {% endif %} as missing_percent,
                    {%- if "count_true" in metric_types -%}
                        {{ gannet.count_true(column) }}
                    {%- else -%} null
                    {% endif %} as count_true,
                    {%- if "count_false" in metric_types -%}
                        {{ gannet.count_false(column) }}
                    {%- else -%} null
                    {% endif %} as count_false,
                    {%- if "not_missing_percent" in metric_types -%}
                        {{ gannet.not_missing_percent(column) }}
                    {%- else -%} null
                    {% endif %} as not_missing_percent,
                    {%- if "sum" in metric_types -%} {{ gannet.sum(column) }}
                    {%- else -%} null
                    {% endif %} as {{ gannet.escape_reserved_keywords("sum") }}
                from filtered_monitored_table
                {%- if timestamp_column %}
                    left join buckets on (gn_bucket_start = start_bucket_in_data)
                {%- endif %}
                    {{
                        gannet.column_monitoring_group_by(
                            timestamp_column, dimensions, prefixed_dimensions
                        )
                    }}
            {%- else %}{{ gannet.empty_column_monitors_cte() }}
            {%- endif %}

        ),

        column_metrics_unpivot as (
            {%- if column_metrics %}
                {# One read of column_metrics, giving a row per metric. A union all with one select
                   per metric makes warehouses such as BigQuery run column_metrics again for each. #}
                select
                    {{ gannet.const_as_string(column_obj.name) }} as gn_column_name,
                    bucket_start,
                    bucket_end,
                    {% if timestamp_column %}
                        {{ gannet.timediff("hour", "bucket_start", "bucket_end") }}
                        as bucket_duration_hours,
                    {% else %} {{ gannet.null_int() }} as bucket_duration_hours,
                    {% endif %}
                    {% if dimensions | length > 0 %}
                        {{
                            gannet.const_as_string(
                                gannet.join_list(dimensions, separator="; ")
                            )
                        }} as dimension,
                        {{
                            gannet.list_concat_with_separator(
                                prefixed_dimensions, separator="; "
                            )
                        }} as dimension_value,
                    {% else %}
                        {{ gannet.null_string() }} as dimension,
                        {{ gannet.null_string() }} as dimension_value,
                    {% endif %}
                    case
                        {%- for metric_name, metric_type in metric_name_to_type.items() %}
                            when gn_metric_name = {{ gannet.gn_quote(metric_name) }}
                            then
                                {{
                                    gannet.gn_cast_as_float(
                                        gannet.escape_reserved_keywords(metric_type)
                                    )
                                }}
                        {%- endfor %}
                    end as metric_value,
                    {{ gannet.gn_cast_as_string("gn_metric_name") }} as metric_name,
                    case
                        {%- for metric_name, metric_type in metric_name_to_type.items() %}
                            when gn_metric_name = {{ gannet.gn_quote(metric_name) }}
                            then {{ gannet.gn_cast_as_string(gannet.gn_quote(metric_type)) }}
                        {%- endfor %}
                    end as metric_type
                from column_metrics
                cross join
                    (
                        {%- for metric_name in metric_name_to_type %}
                            select
                                {{ gannet.gn_cast_as_string(gannet.gn_quote(metric_name)) }}
                                as gn_metric_name
                            {% if not loop.last %}
                                union all
                            {% endif %}
                        {%- endfor %}
                    ) as gn_metric_names
                where
                    {%- for metric_name, metric_type in metric_name_to_type.items() %}
                        (
                            gn_metric_name = {{ gannet.gn_quote(metric_name) }}
                            and {{ gannet.escape_reserved_keywords(metric_type) }}
                            is not null
                        )
                        {% if not loop.last %}
                            or
                        {% endif %}
                    {%- endfor %}
            {%- else %}
                {{
                    gannet.empty_table(
                        [
                            ("gn_column_name", "string"),
                            ("bucket_start", "timestamp"),
                            ("bucket_end", "timestamp"),
                            ("bucket_duration_hours", "int"),
                            ("dimension", "string"),
                            ("dimension_value", "string"),
                            ("metric_name", "string"),
                            ("metric_type", "string"),
                            ("metric_value", "float"),
                        ]
                    )
                }}
            {%- endif %}
        ),

        metrics_final as (
            select
                {{ gannet.gn_cast_as_string(full_table_name_str) }}
                as full_table_name,
                gn_column_name as column_name,
                metric_name,
                metric_type,
                {{ gannet.gn_cast_as_float("metric_value") }} as metric_value,
                {{ gannet.null_string() }} as source_value,
                bucket_start,
                bucket_end,
                bucket_duration_hours,
                dimension,
                dimension_value,
                {{ gannet.dict_to_quoted_json(metric_properties) }}
                as metric_properties
            from column_metrics_unpivot
        )

    select
        {{
            gannet.generate_surrogate_key(
                [
                    "full_table_name",
                    "column_name",
                    "metric_name",
                    "metric_type",
                    "dimension",
                    "dimension_value",
                    "bucket_end",
                    "metric_properties",
                ]
            )
        }} as id,
        full_table_name,
        column_name,
        metric_name,
        metric_type,
        metric_value,
        source_value,
        bucket_start,
        bucket_end,
        bucket_duration_hours,
        {{ gannet.gn_current_timestamp_in_utc() }} as updated_at,
        dimension,
        dimension_value,
        metric_properties
    from metrics_final

{% endmacro %}

{% macro column_monitoring_group_by(
    timestamp_column, dimensions, prefixed_dimensions
) %}
    {% if timestamp_column %}
        group by
            gn_bucket_start,
            gn_bucket_end
            {% if dimensions | length > 0 %}
                , {{ gannet.select_dimensions_columns(prefixed_dimensions) }}
            {% endif %}
    {% elif dimensions | length > 0 %}
        group by {{ gannet.select_dimensions_columns(prefixed_dimensions) }}
    {% endif %}
{% endmacro %}

{# Renders a dimension select list. When aliasing (`as_prefix`), the dimension
   SQL and the alias suffix are resolved per-adapter, so nested struct paths are
   handled where supported and everything else stays byte-identical to previous
   behaviour. Without a prefix the values are already-built column references and
   pass through unchanged. #}
{% macro select_dimensions_columns(dimension_columns, as_prefix="") %}
    {% set select_statements %}
    {%- for column in dimension_columns -%}
      {%- if as_prefix -%}
        {{ gannet.dimension_monitoring_sql(column) }}
        {{- " as " ~ as_prefix ~ "_" ~ gannet.dimension_monitoring_alias(column) -}}
      {%- else -%}
        {{ column }}
      {%- endif -%}
      {%- if not loop.last -%}{{ ", " }}{%- endif -%}
    {%- endfor -%}
    {% endset %}
    {{ return(select_statements) }}
{% endmacro %}
