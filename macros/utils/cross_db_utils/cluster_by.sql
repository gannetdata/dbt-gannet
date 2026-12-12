{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_cluster_by(columns) %}
    {% do return(adapter.dispatch("get_cluster_by", "gannet")(columns)) %}
{% endmacro %}

{%- macro bigquery__get_cluster_by(columns) %}
    {% if not gannet.get_config_var("bigquery_disable_clustering") %}
        {% do return(columns) %}
    {% endif %}
    {% do return(none) %}
{% endmacro %}

{% macro default__get_cluster_by(columns) %} {% do return(none) %} {% endmacro %}
