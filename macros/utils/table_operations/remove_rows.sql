{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro remove_rows(table_name) %}

    {% set remove_rows_query %}
        delete from {{ table_name }}
    {% endset %}
    {% do gannet.run_query(remove_rows_query) %}

{% endmacro %}
