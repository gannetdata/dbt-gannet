{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro clean_gannet_temp_tables() %}
    {% do gannet.clean_current_invocation_test_tables() %}
{% endmacro %}
