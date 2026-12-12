{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro gn_hour_of_day_expression(date_expr) %}
    {{
        return(
            adapter.dispatch("gn_hour_of_day_expression", "gannet")(
                gannet.gn_cast_as_timestamp(date_expr)
            )
        )
    }}
{% endmacro %}

{# Databricks, Spark, Athena, Trino: #}
{% macro default__gn_hour_of_day_expression(date_expr) %}
    hour({{ date_expr }})
{% endmacro %}

{% macro bigquery__gn_hour_of_day_expression(date_expr) %}
    extract(hour from {{ date_expr }})
{% endmacro %}

{% macro postgres__gn_hour_of_day_expression(date_expr) %}
    extract(hour from {{ date_expr }})
{% endmacro %}

{% macro redshift__gn_hour_of_day_expression(date_expr) %}
    extract(hour from {{ date_expr }})
{% endmacro %}

{% macro snowflake__gn_hour_of_day_expression(date_expr) %}
    hour({{ date_expr }})
{% endmacro %}

{% macro fabric__gn_hour_of_day_expression(date_expr) %}
    datepart(hour, {{ date_expr }})
{% endmacro %}

{% macro sqlserver__gn_hour_of_day_expression(date_expr) %}
    {{ gannet.fabric__gn_hour_of_day_expression(date_expr) }}
{% endmacro %}
