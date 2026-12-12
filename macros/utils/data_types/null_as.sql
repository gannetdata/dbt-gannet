{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{%- macro null_int() -%}
    {{ return(adapter.dispatch("null_int", "gannet")()) }}
{%- endmacro -%}

{%- macro default__null_int() -%}
    cast(null as {{ gannet.gn_type_int() }})
{%- endmacro -%}

{%- macro clickhouse__null_int() -%}
    cast(null as Nullable({{ gannet.gn_type_int() }}))
{%- endmacro -%}

{%- macro null_timestamp() -%}
    {{ return(adapter.dispatch("null_timestamp", "gannet")()) }}
{%- endmacro -%}

{%- macro default__null_timestamp() -%}
    cast(null as {{ gannet.gn_type_timestamp() }})
{%- endmacro -%}

{%- macro clickhouse__null_timestamp() -%}
    cast(null as Nullable({{ gannet.gn_type_timestamp() }}))
{%- endmacro -%}

{%- macro null_float() -%}
    cast(null as {{ gannet.gn_type_float() }})
{%- endmacro -%}

{% macro null_string() %}
    {{ return(adapter.dispatch("null_string", "gannet")()) }}
{% endmacro %}

{% macro default__null_string() %}
    cast(null as {{ gannet.gn_type_string() }})
{% endmacro %}

{% macro clickhouse__null_string() %}
    cast(null as Nullable({{ gannet.gn_type_string() }}))
{% endmacro %}

{% macro null_boolean() %} cast(null as {{ gannet.gn_type_bool() }}) {% endmacro %}
