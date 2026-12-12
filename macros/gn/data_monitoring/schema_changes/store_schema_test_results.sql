{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro store_schema_test_results(flattened_test, schema_changes_sql) %}
    {% set gannet_test_results_rows = [] %}
    {% set schema_changes_rows = gannet.agate_to_dicts(
        gannet.run_query(schema_changes_sql)
    ) %}
    {% for schema_changes_row in schema_changes_rows %}
        {% do gannet_test_results_rows.append(
            gannet.get_schema_changes_test_result_row(
                flattened_test, schema_changes_row, schema_changes_rows
            )
        ) %}
    {% endfor %}
    {% do gannet.cache_gannet_test_results_rows(gannet_test_results_rows) %}
{% endmacro %}

{% macro get_schema_changes_test_result_row(
    flattened_test, schema_changes_row, schema_changes_rows
) %}
    {% set gannet_test_row = gannet.get_dbt_test_result_row(
        flattened_test, schema_changes_rows
    ) %}
    {% do gannet_test_row.update(schema_changes_row) %}
    {% do return(gannet_test_row) %}
{% endmacro %}
