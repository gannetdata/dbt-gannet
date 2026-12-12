{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro clean_dbt_columns_temp_tables() %}
    {% do gannet.gn_log("Deleting dbt_columns temp tables") %}
    {% set gannet_database, gannet_schema = (
        gannet.get_package_database_and_schema()
    ) %}
    {% set dbt_columns_temp_tables_relations = dbt_utils.get_relations_by_prefix(
        schema=gannet_schema,
        prefix="dbt_columns__tmp_",
        database=gannet_database,
    ) %}
    {% for temp_relation in dbt_columns_temp_tables_relations %}
        {% do gannet.gn_log("Deleting temp table - " ~ temp_relation) %}
        {% do adapter.drop_relation(temp_relation) %}
    {% endfor %}
{% endmacro %}
