{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_var(config_var_name, env_vars_names) %}
    {% do return(
        gannet.get_config_var(config_var_name)
        or gannet.get_first_env_var(env_vars_names)
    ) %}
{% endmacro %}
