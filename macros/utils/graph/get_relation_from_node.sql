{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_relation_from_node(node) %}
    {% do return(
        adapter.get_relation(
            database=node.database,
            schema=node.schema,
            identifier=gannet.get_table_name_from_node(node),
        )
    ) %}
{% endmacro %}
