{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{#- Cross-adapter concat that wraps dbt.concat().
    Accepts a list of SQL expressions to concatenate.
    On Fabric the result is cast to varchar(4000) because CONCAT() returns nvarchar
    which Fabric Warehouse does not support.

    NOTE: varchar(4000) is a known limitation and may truncate very long strings. -#}
{% macro gn_concat(fields) %}
    {{ return(adapter.dispatch("gn_concat", "gannet")(fields)) }}
{% endmacro %}

{% macro default__gn_concat(fields) %} {{ dbt.concat(fields) }} {% endmacro %}

{% macro fabric__gn_concat(fields) %}
    cast({{ dbt.concat(fields) }} as varchar(4000))
{% endmacro %}

{% macro sqlserver__gn_concat(fields) %}
    {{ gannet.fabric__gn_concat(fields) }}
{% endmacro %}
