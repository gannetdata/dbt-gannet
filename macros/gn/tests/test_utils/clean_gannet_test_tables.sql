{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro clean_current_invocation_test_tables() %}
    {% set test_table_relations = [] %}
    {% set temp_test_table_relations_map = gannet.get_cache(
        "temp_test_table_relations_map"
    ) %}
    {% if temp_test_table_relations_map %}
        {% for test_entry in temp_test_table_relations_map.values() %}
            {% for test_relation in test_entry.values() %}
                {% do test_table_relations.append(test_relation) %}
            {% endfor %}
        {% endfor %}
    {% endif %}
    {% do gannet.clean_gannet_test_tables(test_table_relations) %}
{% endmacro %}


{% macro clean_gannet_test_tables(test_table_relations) %}
    {% if test_table_relations %}
        {# Extra entry-point to clean up tables before dropping the relation #}
        {% do gannet.clean_up_tables(test_table_relations) %}
        {% do gannet.file_log(
            "Deleting temporary Gannet test tables: {}".format(
                test_table_relations
            )
        ) %}
        {% set queries = gannet.get_clean_gannet_test_tables_queries(
            test_table_relations
        ) %}
        {% for query in queries %} {% do gannet.run_query(query) %} {% endfor %}
    {% endif %}
{% endmacro %}


{% macro cleanup_stale_test_tables(hours=24, limit=2000) %}
    {% set gannet_database, gannet_schema = (
        gannet.get_package_database_and_schema()
    ) %}
    {% set table_name_pattern = "test%__tmp_%" %}
    {% set tables = gannet.get_stale_test_tables(
        gannet_database,
        gannet_schema,
        hours,
        table_name_pattern,
        limit,
    ) %}
    {% if tables | length == 0 %}
        {% do gannet.gn_log(
            "No temp tables older than "
            ~ hours
            ~ " hours found - nothing to clean up."
        ) %}
    {% else %}
        {% do gannet.gn_log(
            "Dropping " ~ tables
            | length ~ " temp tables older than " ~ hours ~ " hours."
        ) %}
        {% do gannet.clean_gannet_test_tables(tables) %}
        {% do gannet.gn_log("Done.") %}
    {% endif %}
{% endmacro %}


{% macro get_clean_gannet_test_tables_queries(test_table_relations) %}
    {% do return(
        adapter.dispatch(
            "get_clean_gannet_test_tables_queries", "gannet"
        )(test_table_relations)
    ) %}
{% endmacro %}

{% macro default__get_clean_gannet_test_tables_queries(test_table_relations) %}
    {% do return(
        gannet.get_transaction_clean_gannet_test_tables_queries(
            test_table_relations
        )
    ) %}
{% endmacro %}

{% macro bigquery__get_clean_gannet_test_tables_queries(test_table_relations) %}
    {% do return(
        gannet.get_transactionless_clean_gannet_test_tables_queries(
            test_table_relations
        )
    ) %}
{% endmacro %}

{% macro redshift__get_clean_gannet_test_tables_queries(test_table_relations) %}
    {% do return(
        gannet.get_transactionless_clean_gannet_test_tables_queries(
            test_table_relations
        )
    ) %}
{% endmacro %}

{% macro spark__get_clean_gannet_test_tables_queries(test_table_relations) %}
    {% do return(
        gannet.get_transactionless_clean_gannet_test_tables_queries(
            test_table_relations
        )
    ) %}
{% endmacro %}

{% macro fabricspark__get_clean_gannet_test_tables_queries(test_table_relations) %}
    {{
        return(
            gannet.spark__get_clean_gannet_test_tables_queries(
                test_table_relations
            )
        )
    }}
{% endmacro %}

{% macro clickhouse__get_clean_gannet_test_tables_queries(test_table_relations) %}
    {# Self-hosted clustered ClickHouse installations require tables to be dropped on all cluster nodes explicitly #}
    {% set queries = [] %}
    {% for test_relation in test_table_relations %}
        {% do queries.append(
            "DROP TABLE IF EXISTS {} {} SYNC".format(
                test_relation, on_cluster_clause(test_relation)
            )
        ) %}
    {% endfor %}
    {% do return(queries) %}
{% endmacro %}

{% macro athena__get_clean_gannet_test_tables_queries(test_table_relations) %}
    {# Athena requires explicit backtick quoting for DROP TABLE statements to avoid parsing errors #}
    {% set queries = [] %}
    {% for test_relation in test_table_relations %}
        {% set escaped_database = (
            test_relation.database | replace("`", "``")
            if test_relation.database
            else none
        ) %}
        {% set escaped_schema = test_relation.schema | replace("`", "``") %}
        {% set escaped_identifier = test_relation.identifier | replace("`", "``") %}
        {% if test_relation.database %}
            {% set quoted_relation = "`{}`.`{}`.`{}`".format(
                escaped_database, escaped_schema, escaped_identifier
            ) %}
        {% else %}
            {% set quoted_relation = "`{}`.`{}`".format(
                escaped_schema, escaped_identifier
            ) %}
        {% endif %}
        {% do queries.append("DROP TABLE IF EXISTS {}".format(quoted_relation)) %}
    {% endfor %}
    {% do return(queries) %}
{% endmacro %}

{% macro trino__get_clean_gannet_test_tables_queries(test_table_relations) %}
    {% do return(
        gannet.get_transactionless_clean_gannet_test_tables_queries(
            test_table_relations
        )
    ) %}
{% endmacro %}

{% macro duckdb__get_clean_gannet_test_tables_queries(test_table_relations) %}
    {% do return(
        gannet.get_transactionless_clean_gannet_test_tables_queries(
            test_table_relations
        )
    ) %}
{% endmacro %}

{% macro dremio__get_clean_gannet_test_tables_queries(test_table_relations) %}
    {% do return(
        gannet.get_transactionless_clean_gannet_test_tables_queries(
            test_table_relations
        )
    ) %}
{% endmacro %}

{% macro get_transaction_clean_gannet_test_tables_queries(test_table_relations) %}
    {% set query %}
        BEGIN TRANSACTION;
        {% for test_relation in test_table_relations %}
            DROP TABLE IF EXISTS {{ test_relation }};
        {% endfor %}
        COMMIT;
    {% endset %}
    {% do return([query]) %}
{% endmacro %}

{% macro get_transactionless_clean_gannet_test_tables_queries(
    test_table_relations
) %}
    {% set queries = [] %}
    {% for test_relation in test_table_relations %}
        {% do queries.append("DROP TABLE IF EXISTS {}".format(test_relation)) %}
    {% endfor %}
    {% do return(queries) %}
{% endmacro %}
