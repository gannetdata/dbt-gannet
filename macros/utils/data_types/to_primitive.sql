{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro to_primitive(val) %}
    {% if gannet.is_primitive(val) %} {% do return(val) %}

    {% elif val is mapping %}
        {% set new_dict = {} %}
        {% for k, v in val.items() %}
            {% do new_dict.update({k: gannet.to_primitive(v)}) %}
        {% endfor %}
        {% do return(new_dict) %}

    {% elif val is iterable %}
        {% set new_list = [] %}
        {% for item in val %} {% do new_list.append(gannet.to_primitive(item)) %}
        {% endfor %}
        {% do return(new_list) %}

    {% else %} {% do return(val | string) %}
    {% endif %}
{% endmacro %}
