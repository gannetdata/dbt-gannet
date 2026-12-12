{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro is_gannet_enabled() %}
    {% set database_name, schema_name = gannet.get_package_database_and_schema() %}
    {# Some adapters (e.g. Spark without a catalog) have no database but are still valid #}
    {% do return(database_name is not none or schema_name is not none) %}
{% endmacro %}
