{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro dbt_object_to_dict(agate_table) %}
    {% if gannet.is_dbt_fusion() %} {% do return(agate_table) %} {% endif %}

    {% do return(agate_table.to_dict()) %}
{% endmacro %}
