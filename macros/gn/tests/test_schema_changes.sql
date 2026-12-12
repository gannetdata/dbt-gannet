{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% test schema_changes(model) %}
    {{ config(tags=["gannet-tests"]) }}
    {%- if execute and gannet.is_test_command() and gannet.is_gannet_enabled() %}
        {% set model_relation = gannet.get_model_relation_for_test(
            model, gannet.get_test_model()
        ) %}
        {% if not model_relation %}
            {{
                exceptions.raise_compiler_error(
                    "Unsupported model: "
                    ~ model
                    ~ " (this might happen if you override 'ref' or 'source')"
                )
            }}
        {% endif %}

        {%- if gannet.is_ephemeral_model(model_relation) %}
            {{
                exceptions.raise_compiler_error(
                    "The test is not supported for ephemeral models, model name: {}".format(
                        model_relation.identifier
                    )
                )
            }}
        {%- endif %}
        {% set test_table_name = gannet.get_gannet_test_table_name() %}
        {{ gannet.debug_log("collecting metrics for test: " ~ test_table_name) }}
        {# creates temp relation for schema columns info #}
        {% set database_name, schema_name = (
            gannet.get_package_database_and_schema("gannet")
        ) %}
        {% set tests_schema_name = gannet.get_gannet_tests_schema(
            database_name, schema_name
        ) %}

        {#- get table configuration -#}
        {%- set full_table_name = gannet.relation_to_full_name(model_relation) %}

        {#- query current schema and write to temp test table -#}
        {{ gannet.gn_log("Started testing schema changes on:" ~ full_table_name) }}
        {%- set column_snapshot_query = gannet.get_columns_snapshot_query(
            model_relation, full_table_name
        ) %}
        {{ gannet.debug_log("column_snapshot_query - \n" ~ column_snapshot_query) }}

        {% set temp_table_relation = gannet.create_gannet_test_table(
            database_name,
            tests_schema_name,
            test_table_name,
            "schema_changes",
            column_snapshot_query,
        ) %}

        {# query if there were schema changes since last execution #}
        {% set schema_changes_alert_query = (
            gannet.get_columns_changes_from_last_run_query(
                full_table_name, temp_table_relation
            )
        ) %}
        {{
            gannet.debug_log(
                "schema_changes_alert_query - \n" ~ schema_changes_alert_query
            )
        }}
        {% set flattened_test = gannet.flatten_test(gannet.get_test_model()) %}
        {% do gannet.store_schema_snapshot_tables_in_cache() %}
        {% do gannet.store_schema_test_results(
            flattened_test, schema_changes_alert_query
        ) %}

        {# return schema changes query as standard test query #}
        {{ schema_changes_alert_query }}

    {% else %}

        {# test must run an sql query #}
        {{ gannet.no_results_query() }}

    {% endif %}

{% endtest %}
