{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_test_argument(argument_name, value, model_graph_node) %}
    {% if value is defined and value is not none %} {% do return(value) %} {%- endif %}
    {%- if model_graph_node %}
        {% set gannet_config = gannet.get_gannet_config_from_node(
            model_graph_node
        ) %}
        {% if gannet_config and gannet_config is mapping %}
            {%- if argument_name in gannet_config %}
                {% do return(gannet_config.get(argument_name)) %}
            {%- endif %}
        {% endif %}
    {% endif %}
    {% set config_value = gannet.get_config_var(argument_name) %}
    {% if config_value is defined %} {% do return(config_value) %} {% endif %}
    {% do return(none) %}
{% endmacro %}
