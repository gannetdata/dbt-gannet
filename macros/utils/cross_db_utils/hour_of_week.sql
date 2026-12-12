{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro gn_hour_of_week_expression(date_expr) %}
    {{
        return(
            adapter.dispatch("gn_hour_of_week_expression", "gannet")(
                gannet.gn_cast_as_timestamp(date_expr)
            )
        )
    }}
{% endmacro %}

{# Databricks, Spark: #}
{% macro default__gn_hour_of_week_expression(date_expr) %}
    concat(
        cast(
            date_format({{ date_expr }}, 'EEEE') as {{ gannet.gn_type_string() }}
        ),
        cast(hour({{ date_expr }}) as {{ gannet.gn_type_string() }})
    )
{% endmacro %}

{% macro bigquery__gn_hour_of_week_expression(date_expr) %}
    concat(
        cast(format_date('%A', {{ date_expr }}) as {{ gannet.gn_type_string() }}),
        cast(extract(hour from {{ date_expr }}) as {{ gannet.gn_type_string() }})
    )
{% endmacro %}

{% macro postgres__gn_hour_of_week_expression(date_expr) %}
    concat(
        cast(to_char({{ date_expr }}, 'Day') as {{ gannet.gn_type_string() }}),
        cast(extract(hour from {{ date_expr }}) as {{ gannet.gn_type_string() }})
    )
{% endmacro %}

{% macro redshift__gn_hour_of_week_expression(date_expr) %}
    concat(
        trim(' ' from to_char({{ date_expr }}, 'Day')),
        cast(extract(hour from {{ date_expr }}) as {{ gannet.gn_type_string() }})
    )
{% endmacro %}

{% macro snowflake__gn_hour_of_week_expression(date_expr) %}
    concat(
        cast(
            decode(
                extract('dayofweek',{{ date_expr }}),
                1,
                'Monday',
                2,
                'Tuesday',
                3,
                'Wednesday',
                4,
                'Thursday',
                5,
                'Friday',
                6,
                'Saturday',
                0,
                'Sunday'
            ) as {{ gannet.gn_type_string() }}
        ),
        cast(hour({{ date_expr }}) as {{ gannet.gn_type_string() }})
    )
{% endmacro %}

{% macro athena__gn_hour_of_week_expression(date_expr) %}
    date_format({{ date_expr }}, '%W%H')
{% endmacro %}

{% macro trino__gn_hour_of_week_expression(date_expr) %}
    date_format({{ date_expr }}, '%W%H')
{% endmacro %}

-- fmt: off
{% macro clickhouse__gn_hour_of_week_expression(date_expr) %}
    concat(formatDateTime({{ date_expr }}, '%W'), formatDateTime({{ date_expr }}, '%H'))
{% endmacro %}
-- fmt: on

{% macro vertica__gn_hour_of_week_expression(date_expr) %}
    concat(
        cast(
            trim(
                ' ' from to_char({{ date_expr }}, 'Day')
            ) as {{ gannet.gn_type_string() }}
        ),
        cast(extract(hour from {{ date_expr }}) as {{ gannet.gn_type_string() }})
    )
{% endmacro %}

{% macro fabric__gn_hour_of_week_expression(date_expr) %}
    concat(
        cast(datename(weekday, {{ date_expr }}) as {{ gannet.gn_type_string() }}),
        cast(datepart(hour, {{ date_expr }}) as {{ gannet.gn_type_string() }})
    )
{% endmacro %}

{% macro sqlserver__gn_hour_of_week_expression(date_expr) %}
    {{ gannet.fabric__gn_hour_of_week_expression(date_expr) }}
{% endmacro %}

{% macro duckdb__gn_hour_of_week_expression(date_expr) %}
    concat(
        cast(dayname({{ date_expr }}) as {{ gannet.gn_type_string() }}),
        cast(extract(hour from {{ date_expr }}) as {{ gannet.gn_type_string() }})
    )
{% endmacro %}
