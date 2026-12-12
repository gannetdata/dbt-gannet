{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro on_run_end() %}
    {% if not gannet.is_gannet_enabled() %} {% do return("") %} {% endif %}

    {%- if execute and not gannet.is_docs_command() %}
        {% set gn_cli_run = gannet.get_config_var("gn_cli_run") %}
        {% if not execute or gn_cli_run %} {% do return("") %} {% endif %}

        {% if not gannet.get_config_var("disable_dbt_artifacts_autoupload") %}
            {% do gannet.upload_dbt_artifacts() %}
        {% endif %}

        {% if not gannet.get_config_var("disable_run_results") %}
            {% do gannet.upload_run_results() %}
        {% endif %}

        {% if gannet.is_test_command() and not gannet.get_config_var(
            "disable_tests_results"
        ) %}
            {% do gannet.handle_tests_results() %}
        {% endif %}

        {% if gannet.is_freshness_command() and not gannet.get_config_var(
            "disable_freshness_results"
        ) %}
            {% do gannet.upload_source_freshness() %}
        {% endif %}

        {% if not gannet.get_config_var("disable_dbt_invocation_autoupload") %}
            {% do gannet.upload_dbt_invocation() %}
        {% endif %}

        {# 
        Gannet temp tables are not really temp and should be cleaned on the end of the run.
        We want to make sure we clean the temp tables even if gannet on run end hooks are disabled.

        IMPORTANT! - This must be running last because other hooks are relaying on the temp tables.
      #}
        {% if gannet.get_config_var("clean_gannet_temp_tables") %}
            {% do gannet.clean_gannet_temp_tables() %}
        {% endif %}
    {% endif %}
{% endmacro %}
