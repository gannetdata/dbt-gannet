{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro get_failed_row_count(flattened_test) %}
    {% set test_result = gannet.get_test_result() %}
    {% if config.get("fail_calc").strip() == gannet.get_failed_row_count_calc(
        flattened_test
    ) %}
        {% do gannet.debug_log("Using test failures as failed_rows value.") %}
        {% do return(test_result.failures | int) %}
    {% endif %}
    {% if gannet.did_test_pass(test_result) %} {% do return(none) %} {% endif %}
    {% set failed_row_count_query = gannet.get_failed_row_count_query(
        flattened_test
    ) %}
    {% if failed_row_count_query %}
        {% set result_count = gannet.result_value(failed_row_count_query) %}
        {% do return(result_count) %}
    {% endif %}
    {% do return(none) %}
{% endmacro %}

{% macro get_failed_row_count_query(flattened_test) %}
    {% set failed_row_count_calc = gannet.get_failed_row_count_calc(
        flattened_test
    ) %}
    {% if failed_row_count_calc %}
        {% set failed_row_count_query = gannet.get_failed_row_count_calc_query(
            failed_row_count_calc
        ) %}
        {% do return(failed_row_count_query) %}
    {% endif %}
    {% do return(none) %}
{% endmacro %}

{% macro get_failed_row_count_calc(flattened_test) %}
    {% if "failed_row_count_calc" in flattened_test["meta"] %}
        {% do return(flattened_test["meta"]["failed_row_count_calc"]) %}
    {% endif %}
    {% set common_test_config = gannet.get_common_test_config(flattened_test) %}
    {% if common_test_config %}
        {% do return(common_test_config.get("failed_row_count_calc")) %}
    {% endif %}
    {% do return(none) %}
{% endmacro %}

{% macro get_failed_row_count_calc_query(failed_row_count_calc) %}
    {{
        return(
            adapter.dispatch("get_failed_row_count_calc_query", "gannet")(
                failed_row_count_calc
            )
        )
    }}
{% endmacro %}

{% macro default__get_failed_row_count_calc_query(failed_row_count_calc) %}
    with results as ({{ sql }})
    select
        {{ failed_row_count_calc }}
        as {{ gannet.escape_reserved_keywords("count") }}
    from results
{% endmacro %}

{% macro fabric__get_failed_row_count_calc_query(failed_row_count_calc) %}
    {# Fabric / T-SQL does not support nested CTEs.
       We create a temp table from the test SQL, then select from it.
       The temp table is session-scoped and cleaned up by on_run_end. #}
    {% set tmp_relation = gannet.gn_make_temp_relation(model) %}
    {% do run_query(
        "select * into " ~ tmp_relation ~ " from (" ~ sql ~ ") as __gn_inner"
    ) %}
    select
        {{ failed_row_count_calc }}
        as {{ gannet.escape_reserved_keywords("count") }}
    from {{ tmp_relation }}
{% endmacro %}

{% macro sqlserver__get_failed_row_count_calc_query(failed_row_count_calc) %}
    {{ gannet.fabric__get_failed_row_count_calc_query(failed_row_count_calc) }}
{% endmacro %}
