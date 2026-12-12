{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro empty_gannet_test_results() %}
    {{
        gannet.empty_table(
            [
                ("id", "long_string"),
                ("data_issue_id", "string"),
                ("test_execution_id", "long_string"),
                ("test_unique_id", "long_string"),
                ("model_unique_id", "long_string"),
                ("invocation_id", "string"),
                ("detected_at", "timestamp"),
                ("created_at", "timestamp"),
                ("database_name", "string"),
                ("schema_name", "string"),
                ("table_name", "string"),
                ("column_name", "string"),
                ("test_type", "string"),
                ("test_sub_type", "string"),
                ("test_results_description", "long_string"),
                ("owners", "string"),
                ("tags", "string"),
                ("test_results_query", "long_string"),
                ("other", "string"),
                ("test_name", "long_string"),
                ("test_params", "long_string"),
                ("severity", "string"),
                ("status", "string"),
                ("failures", "bigint"),
                ("test_short_name", "string"),
                ("test_alias", "string"),
                ("result_rows", "long_string"),
                ("failed_row_count", "bigint"),
            ]
        )
    }}
{% endmacro %}

{% macro empty_dbt_source_freshness_results() %}
    {{
        gannet.empty_table(
            [
                ("source_freshness_execution_id", "string"),
                ("unique_id", "string"),
                ("max_loaded_at", "string"),
                ("snapshotted_at", "string"),
                ("generated_at", "string"),
                ("created_at", "timestamp"),
                ("max_loaded_at_time_ago_in_s", "float"),
                ("status", "string"),
                ("error", "string"),
                ("compile_started_at", "string"),
                ("compile_completed_at", "string"),
                ("execute_started_at", "string"),
                ("execute_completed_at", "string"),
                ("invocation_id", "string"),
                ("warn_after", "string"),
                ("error_after", "string"),
                ("filter", "long_string"),
            ]
        )
    }}
{% endmacro %}

{% macro empty_data_monitoring_metrics(with_created_at=true) %}
    {{
        return(
            adapter.dispatch("empty_data_monitoring_metrics", "gannet")(
                with_created_at
            )
        )
    }}
{% endmacro %}

{% macro default__empty_data_monitoring_metrics(with_created_at=true) %}
    {% set columns = [
        ("id", "string"),
        ("full_table_name", "string"),
        ("column_name", "string"),
        ("metric_name", "string"),
        ("metric_type", "string"),
        ("metric_value", "float"),
        ("source_value", "string"),
        ("bucket_start", "timestamp"),
        ("bucket_end", "timestamp"),
        ("bucket_duration_hours", "int"),
        ("updated_at", "timestamp"),
        ("dimension", "string"),
        ("dimension_value", "string"),
        ("metric_properties", "string"),
    ] %}
    {% if with_created_at %}
        {% do columns.append(("created_at", "timestamp")) %}
    {% endif %}
    {{ gannet.empty_table(columns) }}
{% endmacro %}

{% macro clickhouse__empty_data_monitoring_metrics(with_created_at=true) %}
    {% set columns = [
        ("id", "string"),
        ("full_table_name", "Nullable(string)"),
        ("column_name", "Nullable(string)"),
        ("metric_name", "Nullable(string)"),
        ("metric_type", "Nullable(string)"),
        ("metric_value", "Nullable(float)"),
        ("source_value", "Nullable(string)"),
        ("bucket_start", "timestamp"),
        ("bucket_end", "timestamp"),
        ("bucket_duration_hours", "Nullable(int)"),
        ("updated_at", "Nullable(timestamp)"),
        ("dimension", "Nullable(string)"),
        ("dimension_value", "Nullable(string)"),
        ("metric_properties", "string"),
    ] %}
    {% if with_created_at %}
        {% do columns.append(("created_at", "Nullable(timestamp)")) %}
    {% endif %}
    {{ gannet.empty_table(columns) }}
{% endmacro %}

{% macro empty_schema_columns_snapshot() %}
    {{
        gannet.empty_table(
            [
                ("column_state_id", "string"),
                ("full_column_name", "string"),
                ("full_table_name", "string"),
                ("column_name", "string"),
                ("data_type", "string"),
                ("is_new", "boolean"),
                ("detected_at", "timestamp"),
                ("created_at", "timestamp"),
            ]
        )
    }}
{% endmacro %}


{% macro empty_column_monitors_cte() %}
    {%- set column_monitors_list = gannet.get_agg_column_monitors() %}
    {%- set columns_definition = [("column_name", "string"), ("bucket", "timestamp")] %}
    {%- for monitor in column_monitors_list %}
        {%- do columns_definition.append((monitor, "int")) -%}
    {%- endfor %}
    {{ gannet.empty_table(columns_definition) }}
{% endmacro %}


{% macro empty_table(column_name_and_type_list) %}

    {%- set empty_table_query -%}
        select * from (
            select
            {%- for column in column_name_and_type_list -%}
                {{ gannet.empty_column(column[0], column[1]) }} {%- if not loop.last -%},{%- endif %}
            {%- endfor %}
        ) as empty_table
        where 1 = 0
    {%- endset -%}

    {{- return(empty_table_query) -}}

{% endmacro %}


{% macro empty_column(column_name, data_type) %}

    {%- set dummy_values = gannet.dummy_values() %}

    {%- set column_name = gannet.escape_reserved_keywords(column_name) %}

    {%- if data_type == "boolean" %}
        cast(
            {{ dummy_values["boolean"] }} as {{ gannet.gn_type_bool() }}
        ) as {{ column_name }}
    {%- elif data_type == "timestamp" -%}
        cast(
            '{{ dummy_values['timestamp'] }}' as {{ gannet.gn_type_timestamp() }}
        ) as {{ column_name }}
    {%- elif data_type == "int" %}
        cast(
            {{ dummy_values["int"] }} as {{ gannet.gn_type_int() }}
        ) as {{ column_name }}
    {%- elif data_type == "bigint" %}
        cast(
            {{ dummy_values["bigint"] }} as {{ gannet.gn_type_bigint() }}
        ) as {{ column_name }}
    {%- elif data_type == "float" %}
        cast(
            {{ dummy_values["float"] }} as {{ gannet.gn_type_float() }}
        ) as {{ column_name }}
    {%- elif data_type == "long_string" %}
        cast(
            '{{ dummy_values['long_string'] }}'
            as {{ gannet.gn_type_long_string() }}
        ) as {{ column_name }}
    {%- elif data_type == "Nullable(string)" %}
        cast(
            '{{ dummy_values['string'] }}' as Nullable(
                {{ gannet.gn_type_string() }}
            )
        ) as {{ column_name }}
    {%- elif data_type == "Nullable(timestamp)" -%}
        cast(
            '{{ dummy_values['timestamp'] }}' as Nullable(
                {{ gannet.gn_type_timestamp() }}
            )
        ) as {{ column_name }}
    {%- elif data_type == "Nullable(float)" -%}
        cast(
            {{ dummy_values["float"] }} as Nullable({{ gannet.gn_type_float() }})
        ) as {{ column_name }}
    {%- elif data_type == "Nullable(int)" -%}
        cast(
            {{ dummy_values["int"] }} as Nullable({{ gannet.gn_type_int() }})
        ) as {{ column_name }}
    {%- else %}
        cast(
            '{{ dummy_values['string'] }}' as {{ gannet.gn_type_string() }}
        ) as {{ column_name }}
    {%- endif %}

{% endmacro %}


{% macro dummy_values() %}
    {{ return(adapter.dispatch("dummy_values", "gannet")()) }}
{% endmacro %}

{% macro default__dummy_values() %}
    {%- set dummy_values = {
        "string": "dummy_string",
        "long_string": "this_is_just_a_long_dummy_string",
        "boolean": "True",
        "int": 123456789,
        "bigint": 31474836478,
        "float": 123456789.99,
        "timestamp": "2091-02-17",
    } %}
    {{ return(dummy_values) }}
{% endmacro %}

{# T-SQL does not have boolean literals True/False.
   Use 1 which can be cast to bit. #}
{% macro fabric__dummy_values() %}
    {%- set dummy_values = {
        "string": "dummy_string",
        "long_string": "this_is_just_a_long_dummy_string",
        "boolean": 1,
        "int": 123456789,
        "bigint": 31474836478,
        "float": 123456789.99,
        "timestamp": "2091-02-17",
    } %}
    {{ return(dummy_values) }}
{% endmacro %}

{% macro sqlserver__dummy_values() %}
    {% do return(gannet.fabric__dummy_values()) %}
{% endmacro %}
