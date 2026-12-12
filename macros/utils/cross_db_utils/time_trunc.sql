{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{# Same as date trunc, but casts the time/date expression to timestamp #}
{% macro gn_time_trunc(date_part, date_expression) -%}
    {{
        return(
            adapter.dispatch("gn_time_trunc", "gannet")(
                date_part, date_expression
            )
        )
    }}
{%- endmacro %}

{% macro default__gn_time_trunc(date_part, date_expression) %}
    date_trunc(
        '{{date_part}}',
        cast({{ date_expression }} as {{ gannet.gn_type_timestamp() }})
    )
{% endmacro %}

{% macro bigquery__gn_time_trunc(date_part, date_expression) %}
    timestamp_trunc(cast({{ date_expression }} as timestamp), {{ date_part }})
{% endmacro %}

{% macro fabric__gn_time_trunc(date_part, date_expression) %}
    datetrunc(
        {{ date_part }},
        cast({{ date_expression }} as {{ gannet.gn_type_timestamp() }})
    )
{% endmacro %}

{% macro sqlserver__gn_time_trunc(date_part, date_expression) %}
    {{ gannet.fabric__gn_time_trunc(date_part, date_expression) }}
{% endmacro %}
