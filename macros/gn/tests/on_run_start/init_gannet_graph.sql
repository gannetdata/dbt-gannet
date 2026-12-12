{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro init_gannet_graph() %}
    {% do graph.setdefault(
        "gannet",
        {
            "gannet_test_results": {},
            "gannet_test_failed_row_counts": {},
            "tests_schema_name": none,
            "tables": {
                "metrics": {"relations": [], "rows": []},
                "schema_snapshots": [],
            },
            "temp_test_table_relations_map": {},
            "duration_context_stack": {},
            "microbatch_compiled_code_by_unique_id": {},
        },
    ) %}
{% endmacro %}
