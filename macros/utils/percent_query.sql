{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro gn_percent(value, total) %}
    {% set value = gannet.gn_cast_as_float(value) %}
    {% set total = gannet.gn_cast_as_float(total) %}
    {% set query %}
      round({{ gannet.gn_cast_as_numeric('{} / nullif({}, 0) * 100.0'.format(value, total)) }}, 3)
    {% endset %}
    {% do return(query) %}
{% endmacro %}

{% macro gn_not_percent(value, total) %}
    {% set value = gannet.gn_cast_as_float(value) %}
    {% set total = gannet.gn_cast_as_float(total) %}
    {% set query %}
      round({{ gannet.gn_cast_as_numeric('100 - ({} / nullif({}, 0) * 100.0)'.format(value, total)) }}, 3)
    {% endset %}
    {% do return(query) %}
{% endmacro %}
