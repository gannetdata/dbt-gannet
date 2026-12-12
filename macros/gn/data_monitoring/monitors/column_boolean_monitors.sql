{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro count_true(column_name) -%}
    {%- set bool_expr = (
        "cast(" ~ column_name ~ " as " ~ gannet.gn_type_bool() ~ ")"
    ) -%}
    coalesce(
        sum(case when {{ gannet.gn_is_true(bool_expr) }} then 1 else 0 end), 0
    )
{%- endmacro %}

{% macro count_false(column_name) -%}
    {%- set bool_expr = (
        "cast(" ~ column_name ~ " as " ~ gannet.gn_type_bool() ~ ")"
    ) -%}
    coalesce(
        sum(case when {{ gannet.gn_is_false(bool_expr) }} then 1 else 0 end), 0
    )
{%- endmacro %}
