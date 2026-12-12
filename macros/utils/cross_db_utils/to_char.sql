{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro gn_to_char(column, format) -%}
    {{ return(adapter.dispatch("gn_to_char", "gannet")(column, format)) }}
{%- endmacro %}

{# Snowflake and Redshift/Postgres #}
{% macro default__gn_to_char(column, format) %}
    to_char({{ column }}
    {%- if format %}, '{{ format }}')
    {%- else %}, 'YYYY-MM-DD HH:MI:SS')
    {%- endif %}
{% endmacro %}

{% macro bigquery__gn_to_char(column, format) %}
    cast({{ column }} as string
    {%- if format %} format '{{ format }}')
    {%- else %})
    {%- endif %}
{% endmacro %}

{% macro spark__gn_to_char(column, format) %}
    date_format({{ column }}
    {%- if format %}, '{{ format }}')
    {%- else %}, 'YYYY-MM-DD HH:MI:SS')
    {%- endif %}
{% endmacro %}

{% macro fabricspark__gn_to_char(column, format) %}
    {{ return(gannet.spark__gn_to_char(column, format)) }}
{% endmacro %}

{% macro fabric__gn_to_char(column, format) %}
    convert(varchar, {{ column }}
    {%- if format %}, {{ format }})
    {%- else %}, 120)
    {%- endif %}
{% endmacro %}

{% macro sqlserver__gn_to_char(column, format) %}
    {{ gannet.fabric__gn_to_char(column, format) }}
{% endmacro %}
