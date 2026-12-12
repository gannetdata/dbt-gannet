{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro create_gannet_tests_schema() %}
    {% if execute and gannet.is_test_command() %}
        {% set database_name, schema_name = (
            gannet.get_package_database_and_schema("gannet")
        ) %}
        {% set tests_schema_name = gannet.get_gannet_tests_schema(
            database_name, schema_name
        ) %}
        {%- if tests_schema_name != schema_name and not adapter.check_schema_exists(
            database_name, tests_schema_name
        ) %}
            {{ gannet.gn_log("Creating Gannet's tests schema.") }}
            {% set schema_relation = api.Relation.create(
                database=database_name, schema=tests_schema_name
            ).without_identifier() %}
            {%- do dbt.create_schema(schema_relation) %}
            {% do adapter.commit() %}
        {%- endif %}
    {% endif %}
    {{ return("") }}
{% endmacro %}
