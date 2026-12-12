{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro insensitive_get_dict_value(dict, key, default) -%}
    {% set value = gannet.safe_get_with_default(dict, key) %}
    {%- if value is not none -%} {{- return(value) -}} {%- endif %}
    {% set value = gannet.safe_get_with_default(dict, key.lower()) %}
    {%- if value is not none -%} {{- return(value) -}} {%- endif %}
    {% set value = gannet.safe_get_with_default(dict, key.upper()) %}
    {%- if value is not none -%} {{- return(value) -}} {%- endif %}
    {%- if default is defined -%} {{- return(default) -}}
    {% else %} {{ return(none) }}
    {% endif %}
{%- endmacro %}
