{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_columns_in_project() %}
    {% set configured_schemas = gannet.get_configured_schemas_from_graph() %}
    {{ gannet.get_columns_by_schemas(configured_schemas) }}
{% endmacro %}
