{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro try_cast_column_to_timestamp(table_relation, timestamp_column) %}
    {{
        return(
            adapter.dispatch("try_cast_column_to_timestamp", "gannet")(
                table_relation, timestamp_column
            )
        )
    }}
{%- endmacro %}

{% macro default__try_cast_column_to_timestamp(table_relation, timestamp_column) %}
    {# We try casting for Snowflake, Bigquery and Databricks as these support safe cast and the query will not fail if the cast fails #}
    {%- set query %}
        select {{ gannet.gn_safe_cast(timestamp_column, gannet.gn_type_timestamp()) }} as timestamp_column
        from {{ table_relation }}
        where {{ timestamp_column }} is not null
        limit 1
    {%- endset %}

    {%- set result = gannet.result_value(query) %}
    {%- if result is not none %} {{ return(true) }} {%- endif %}
    {{ return(false) }}

{% endmacro %}

{% macro postgres__try_cast_column_to_timestamp(table_relation, timestamp_column) %}
    {{ return(false) }}
{% endmacro %}

{% macro fabric__try_cast_column_to_timestamp(table_relation, timestamp_column) %}
    {%- set query %}
        select top 1 1
        from {{ table_relation }}
        where {{ timestamp_column }} is not null
            and try_cast({{ timestamp_column }} as {{ gannet.gn_type_timestamp() }}) is not null
    {%- endset %}

    {%- set result = gannet.result_value(query) %}
    {%- if result is not none %} {{ return(true) }} {%- endif %}
    {{ return(false) }}

{% endmacro %}

{% macro sqlserver__try_cast_column_to_timestamp(table_relation, timestamp_column) %}
    {% do return(
        gannet.fabric__try_cast_column_to_timestamp(
            table_relation, timestamp_column
        )
    ) %}
{% endmacro %}
