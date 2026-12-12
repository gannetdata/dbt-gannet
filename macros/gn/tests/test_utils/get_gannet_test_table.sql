{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_gannet_test_table(test_name, table_type) %}
    {% if execute %}
        {% set test_entry = gannet.get_cache(
            "temp_test_table_relations_map"
        ).setdefault(test_name, {}) %}
        {% do return(test_entry.get(table_type)) %}
    {% endif %}
    {% do return(none) %}
{% endmacro %}
