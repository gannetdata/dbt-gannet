{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro gn_safe_cast(field, type) %}
    {{ return(adapter.dispatch("gn_safe_cast", "gannet")(field, type)) }}
{% endmacro %}

{% macro default__gn_safe_cast(field, type) %}
    {% set macro = dbt.safe_cast or dbt_utils.safe_cast %}
    {% if not macro %}
        {{ exceptions.raise_compiler_error("Did not find a `safe_cast` macro.") }}
    {% endif %}
    {{ return(macro(field, type)) }}
{% endmacro %}

{% macro spark__gn_safe_cast(field, type) %}
    try_cast({{ field }} as {{ type }})
{% endmacro %}

{% macro fabricspark__gn_safe_cast(field, type) %}
    {{ return(gannet.spark__gn_safe_cast(field, type)) }}
{% endmacro %}
