{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_test_execution_id() %}
    {{ return(gannet.get_node_execution_id(model)) }}
{% endmacro %}
