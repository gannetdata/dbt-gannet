{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro create_model_baseline_table(
    baseline_columns, database_name, schema_name, test_name
) %}
    {% set empty_table_query = gannet.empty_table(
        [("column_name", "string"), ("data_type", "string")]
    ) %}
    {% set baseline_table_relation = gannet.create_gannet_test_table(
        database_name,
        schema_name,
        test_name | lower,
        "schema_baseline",
        empty_table_query,
    ) %}
    {% do gannet.insert_rows(
        baseline_table_relation,
        baseline_columns,
        should_commit=True,
        chunk_size=gannet.get_config_var("dbt_artifacts_chunk_size"),
    ) %}
    {% do return(baseline_table_relation) %}
{% endmacro %}
