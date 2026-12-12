{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro null_count(column_name) %}
    coalesce(sum(case when {{ column_name }} is null then 1 else 0 end), 0)
{% endmacro %}

{% macro null_percent(column_name) %}
    {{
        gannet.gn_percent(
            gannet.null_count(column_name), gannet.row_count()
        )
    }}
{% endmacro %}

{% macro not_null_percent(column_name) %}
    {{
        gannet.gn_not_percent(
            gannet.null_count(column_name), gannet.row_count()
        )
    }}
{% endmacro %}
