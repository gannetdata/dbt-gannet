{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro gn_is_datetime(val) %}
    {# Duck-typed check for date/datetime objects (works on both dbt-core and Fusion) #}
    {% do return(
        val is not none
        and val is not string
        and val is not mapping
        and val.year is defined
    ) %}
{% endmacro %}
