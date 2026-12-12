{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro gn_quote(str) %}
    {% set escaped_str = gannet.escape_special_chars(str) %}
    {% do return("'{}'".format(escaped_str)) %}
{% endmacro %}

{% macro dict_to_quoted_json(d) %}
    {% do return(
        gannet.gn_cast_as_string(
            gannet.gn_quote(tojson(d, sort_keys=true))
        )
    ) %}
{% endmacro %}

{%- macro gn_quote_column(column_name) -%}
    {% if adapter.quote(column_name[1:-1]) == column_name %} {{ return(column_name) }}
    {% else %}
        {% set quoted_column = adapter.quote(column_name) %} {{ return(quoted_column) }}
    {% endif %}
{%- endmacro -%}
