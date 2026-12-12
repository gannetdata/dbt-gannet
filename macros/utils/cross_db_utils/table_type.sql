{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_default_table_type() %}
    {% do return(adapter.dispatch("get_default_table_type", "gannet")()) %}
{% endmacro %}

{%- macro athena__get_default_table_type() %} {% do return("iceberg") %} {% endmacro %}

{% macro default__get_default_table_type() %} {% do return(none) %} {% endmacro %}
