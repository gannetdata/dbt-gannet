{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_columns_by_schemas(configured_schemas) %}
    {%- if configured_schemas | length > 0 -%}
        {{
            gannet.union_macro_queries(
                configured_schemas, gannet.get_columns_from_information_schema
            )
        }}
    {%- else %} {{ gannet.get_empty_columns_from_information_schema_table() }}
    {%- endif %}
{% endmacro %}
