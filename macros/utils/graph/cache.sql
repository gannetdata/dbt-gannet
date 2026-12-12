{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro set_cache(entry, val) %}
    {% do graph.setdefault("gannet", {}).update({entry: val}) %}
{% endmacro %}

{% macro get_cache(entry, default=none) %}
    {% do return(graph.setdefault("gannet", {}).get(entry, default)) %}
{% endmacro %}

{% macro setdefault_cache(entry, default=none) %}
    {% do return(graph.setdefault("gannet", {}).setdefault(entry, default)) %}
{% endmacro %}
