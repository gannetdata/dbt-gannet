{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_gannet_package_version() %}
    {% set conf = gannet.get_runtime_config() %}
    {% do return(conf.dependencies["gannet"].version) %}
{% endmacro %}
