{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro render_run_query(prerendered_query) %}
    {% set results = gannet.run_query(render(prerendered_query)) %}
    {% do return(gannet.agate_to_dicts(results)) %}
{% endmacro %}
