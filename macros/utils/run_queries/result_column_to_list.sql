{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro result_column_to_list(single_column_query) %}
    {% set query_result = gannet.run_query(single_column_query) %}
    {% do return(query_result.columns[0]) %}
{% endmacro %}
