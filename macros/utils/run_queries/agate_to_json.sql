{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro agate_to_json(agate_table) %}
    {% set serializable_rows = gannet.agate_to_dicts(agate_table) %}
    {{ return(tojson(serializable_rows)) }}
{% endmacro %}
