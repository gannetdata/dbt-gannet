{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro to_sql_list(ls) %}
    {% set rendered_items = [] %}
    {% for item in ls %}
        {% do rendered_items.append(gannet.render_value(item)) %}
    {% endfor %}

    ({{ rendered_items | join(", ") }})
{% endmacro %}
