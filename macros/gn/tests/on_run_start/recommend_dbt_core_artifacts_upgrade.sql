{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro recommend_dbt_core_artifacts_upgrade() %}
    {% if gannet.get_config_var("mute_dbt_upgrade_recommendation") %}
        {% do return(none) %}
    {% endif %}

    {% set major, minor, revision = dbt_version.split(".") %}
    {% set major = major | int %}
    {% set minor = minor | int %}
    {% if major < 1 or major == 1 and minor < 4 %}
        {%- set msg %}
You are using dbt version {{ dbt_version }}.
Gannet introduced major performance improvements for dbt version 1.4.0 or later.
This message can be muted by setting the 'mute_dbt_upgrade_recommendation' var to true.
        {% endset %}
        {% do log(msg, info=true) %}
    {% endif %}
{% endmacro %}
