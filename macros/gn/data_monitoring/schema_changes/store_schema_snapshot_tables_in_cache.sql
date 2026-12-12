{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro store_schema_snapshot_tables_in_cache() %}
    {% set schema_snapshots_tables_cache = gannet.get_cache("tables").get(
        "schema_snapshots"
    ) %}
    {% set schema_snapshots_table = gannet.get_gannet_test_table(
        gannet.get_gannet_test_table_name(), "schema_changes"
    ) %}
    {% if schema_snapshots_table %}
        {% do schema_snapshots_tables_cache.append(schema_snapshots_table) %}
    {% endif %}
{% endmacro %}
