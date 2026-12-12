{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_start_bucket_in_data(timestamp_column, min_bucket_start, time_bucket) %}
    {% set time_bucket = gannet.get_datediff_time_bucket(time_bucket) %}
    {% set bucket_start_datediff_expr %}
      floor({{ gannet.gn_datediff(min_bucket_start, gannet.gn_cast_as_timestamp(timestamp_column), time_bucket.period) }} / {{ time_bucket.count }}) * {{ time_bucket.count }}
    {% endset %}
    {% do return(
        gannet.gn_cast_as_timestamp(
            gannet.gn_timeadd(
                time_bucket.period,
                gannet.gn_cast_as_int(bucket_start_datediff_expr),
                min_bucket_start,
            )
        )
    ) %}
{% endmacro %}
