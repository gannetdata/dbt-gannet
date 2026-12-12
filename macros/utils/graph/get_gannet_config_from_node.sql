{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_gannet_config_from_node(node) %}
    {% set res = {} %}
    {% set node_config = node.get("config") %}
    {% if node_config %}
        {% set gannet_config = node.config.get("gannet") %}
        {% if gannet_config and gannet_config is mapping %}
            {% do res.update(gannet_config) %}
        {% endif %}
        {% set config_meta = node.config.get("meta") %}
        {% if config_meta and config_meta is mapping %}
            {% set gannet_config = config_meta.get("gannet") %}
            {% if gannet_config and gannet_config is mapping %}
                {% do res.update(gannet_config) %}
            {% endif %}
        {% endif %}
    {% endif %}
    {% set node_meta = node.get("meta") %}
    {% if node_meta and node_meta is mapping %}
        {% set gannet_config = node_meta.get("gannet") %}
        {% if gannet_config and gannet_config is mapping %}
            {% do res.update(gannet_config) %}
        {% endif %}
    {% endif %}
    {{ return(res) }}
{% endmacro %}
