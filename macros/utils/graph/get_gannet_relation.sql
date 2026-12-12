{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_gannet_relation(identifier) %}
    {%- if execute %}
        {%- set identifier_node = gannet.get_node(
            "model.gannet." ~ identifier
        ) %}
        {%- if identifier_node -%}
            {%- set identifier_alias = gannet.safe_get_with_default(
                identifier_node, "alias", identifier
            ) %}
            {% set gannet_database, gannet_schema = (
                identifier_node.database,
                identifier_node.schema,
            ) %}
        {%- else -%}
            {% set identifier_alias = identifier %}
            {% set gannet_database, gannet_schema = (
                gannet.get_package_database_and_schema()
            ) %}
        {%- endif -%}
        {% if this and this.database == gannet_database and this.schema == gannet_schema and this.identifier == identifier_alias %}
            {% do return(this) %}
        {% endif %}
        {% set relation = adapter.get_relation(
            gannet_database, gannet_schema, identifier_alias
        ) %}
        {% if relation is not none %} {% do return(relation) %} {% endif %}
        {# Relation not found in the target schema. Under dbt deferral
           (--favor-state / --defer) the Gannet models may exist only
           in the deferred (e.g. prod) schema and not in the current
           target. Construct a relation from the graph node coordinates
           so the generated SQL references the correct schema instead of
           rendering "from None". #}
        {% set is_defer = (
            (
                invocation_args_dict.get("defer", false)
                or invocation_args_dict.get("favor_state", false)
            )
            if invocation_args_dict
            else false
        ) %}
        {% if identifier_node and is_defer %}
            {% do return(
                api.Relation.create(
                    database=gannet_database,
                    schema=gannet_schema,
                    identifier=identifier_alias,
                )
            ) %}
        {% endif %}
        {% do return(none) %}
    {%- endif %}
{% endmacro %}
