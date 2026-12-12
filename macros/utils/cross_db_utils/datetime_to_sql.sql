{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro gn_datetime_to_sql(dt) %}
    {% do return(adapter.dispatch("gn_datetime_to_sql", "gannet")(dt)) %}
{% endmacro %}

{% macro default__gn_datetime_to_sql(dt) %}
    {% do return(gannet.gn_quote(dt)) %}
{% endmacro %}

{% macro dremio__gn_datetime_to_sql(dt) %}
    {% if dt is string %}
        {% if "T" in dt %} {% set dt = modules.datetime.datetime.fromisoformat(dt) %}
        {% else %} {% do return(gannet.gn_quote(dt)) %}
        {% endif %}
    {% endif %}

    {% do return(gannet.gn_quote(dt.strftime(gannet.get_time_format()))) %}
{% endmacro %}
