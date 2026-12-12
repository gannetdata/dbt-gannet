{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro store_metrics_table_in_cache() %}
    {% set metrics_tables_cache = (
        gannet.get_cache("tables").get("metrics").get("relations")
    ) %}
    {% set metrics_table = gannet.get_gannet_test_table(
        gannet.get_gannet_test_table_name(), "metrics"
    ) %}
    {% if metrics_table %}
        {% do metrics_tables_cache.append(metrics_table) %}
    {% endif %}
{% endmacro %}
