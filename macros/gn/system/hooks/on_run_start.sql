{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro on_run_start() %}
    {% if not gannet.is_gannet_enabled() %} {% do return("") %} {% endif %}

    {% set gn_cli_run = gannet.get_config_var("gn_cli_run") %}
    {% if not execute or gn_cli_run %} {{ return("") }} {% endif %}

    {% do gannet.recommend_dbt_core_artifacts_upgrade() %}
    {% set runtime_config = gannet.get_gannet_runtime_config(
        include_defaults=false
    ) %}
    {% set gannet_database, gannet_schema = (
        gannet.get_package_database_and_schema()
    ) %}
    {% set gannet_version = gannet.get_gannet_package_version() %}
    {% set runtime = {
        "config": runtime_config,
        "dbt_version": dbt_version,
        "gannet_version": gannet_version,
        "database": gannet_database,
        "schema": gannet_schema,
    } %}
    {% do gannet.gn_log("Runtime data: " ~ tojson(runtime), info=True) %}
    {% do gannet.init_gannet_graph() %}

    {% if gannet.is_test_command() %}
        {{ gannet.create_gannet_tests_schema() }}
    {% endif %}
{% endmacro %}
