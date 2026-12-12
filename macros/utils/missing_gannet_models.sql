{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_missing_gannet_models_err_msg() %}
    {% set gannet_db, gannet_schema = (
        gannet.get_package_database_and_schema()
    ) %}
    {% do return(
        "Missing Gannet models in '{}.{}'. Please run 'dbt run -s gannet --target {}'.".format(
            gannet_db, gannet_schema, target.name
        )
    ) %}
{% endmacro %}

{% macro warn_missing_gannet_models() %}
    {% do exceptions.warn(gannet.get_missing_gannet_models_err_msg()) %}
{% endmacro %}

{% macro raise_missing_gannet_models() %}
    {% do exceptions.raise_compiler_error(
        gannet.get_missing_gannet_models_err_msg()
    ) %}
{% endmacro %}
