{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_configured_databases_from_graph() %}
    {% set schema_tuples = gannet.get_configured_schemas_from_graph() %}
    {% do return(schema_tuples | map(attribute=0) | unique) %}
{% endmacro %}
