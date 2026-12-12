{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_time_format() %} {% do return("%Y-%m-%d %H:%M:%S") %} {% endmacro %}

{% macro run_started_at_as_string() %}
    {% do return(
        gannet.get_run_started_at().strftime(gannet.get_time_format())
    ) %}
{% endmacro %}

{% macro datetime_now_utc_as_string() %}
    {% do return(
        modules.datetime.datetime.utcnow().strftime(
            gannet.get_time_format()
        )
    ) %}
{% endmacro %}

{% macro current_timestamp_column() %}
    cast(
        {{ gannet.gn_current_timestamp_in_utc() }}
        as {{ gannet.gn_type_timestamp() }}
    )
{% endmacro %}

{% macro datetime_now_utc_as_timestamp_column() %}
    cast(
        '{{ gannet.datetime_now_utc_as_string() }}'
        as {{ gannet.gn_type_timestamp() }}
    )
{% endmacro %}
