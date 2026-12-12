{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro list_concat_with_separator(item_list, separator, handle_nulls=true) %}
    {{
        return(
            adapter.dispatch("list_concat_with_separator", "gannet")(
                item_list, separator, handle_nulls
            )
        )
    }}
{% endmacro %}

{% macro default__list_concat_with_separator(
    item_list, separator, handle_nulls=true
) %}
    {% set new_list = [] %}
    {% for item in item_list %}
        {% set new_item = gannet.gn_quote(item) %}
        {% if handle_nulls %}
            {% set new_item = (
                "case when "
                ~ gannet.gn_cast_as_string(item)
                ~ " is null then 'NULL' else "
                ~ gannet.gn_cast_as_string(item)
                ~ " end"
            ) %}
        {% endif %}
        {% do new_list.append(new_item) %}
        {% if not loop.last %}
            {% do new_list.append(gannet.gn_quote(separator)) %}
        {% endif %}
    {% endfor %}
    {%- set result -%}{{ gannet.gn_concat(new_list) }}{%- endset -%}
    {{ return(result | trim) }}
{% endmacro %}

{% macro clickhouse__list_concat_with_separator(
    item_list, separator, handle_nulls=true
) %}
    {% set new_list = [] %}
    {% for item in item_list %}
        {% set new_item = gannet.gn_quote(item) %}
        {% if handle_nulls %}
            {# In ClickHouse, CAST(NULL, 'String') fails because String is non-Nullable.
               Check for NULL before casting to avoid the error. #}
            {% set new_item = (
                "case when "
                ~ item
                ~ " is null then 'NULL' else "
                ~ gannet.gn_cast_as_string(item)
                ~ " end"
            ) %}
        {% endif %}
        {% do new_list.append(new_item) %}
        {% if not loop.last %}
            {% do new_list.append(gannet.gn_quote(separator)) %}
        {% endif %}
    {% endfor %}
    {{ return(gannet.join_list(new_list, " || ")) }}
{% endmacro %}
