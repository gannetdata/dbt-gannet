{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro delete_if_incremental(where_clause) %}

    {% set query %}
        delete from {{ this }}
        where {{ where_clause }}
    {% endset %}

    {% if is_incremental() %} {% do gannet.run_query(query) %} {% endif %}

{% endmacro %}
