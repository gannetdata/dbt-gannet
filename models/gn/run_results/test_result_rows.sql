{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{{
    config(
        materialized="incremental",
        on_schema_change="append_new_columns",
        indexes=gannet.get_indexes_for_model(
            "test_result_rows",
            [
                {"columns": ["created_at"]},
                {"columns": ["gannet_test_results_id"]},
                {"columns": ["detected_at"]},
            ],
        ),
        partition_by=gannet.get_partition_by(),
        full_refresh=gannet.get_config_var("gannet_full_refresh"),
        meta={
            "timestamp_column": "created_at",
            "prev_timestamp_column": "detected_at",
        },
        table_type=gannet.get_default_table_type(),
        incremental_strategy=gannet.get_append_only_incremental_strategy(),
    )
}}

-- depends_on: {{ ref('gannet_test_results') }}
{{
    gannet.empty_table(
        [
            ("gannet_test_results_id", "long_string"),
            ("result_row", "long_string"),
            ("detected_at", "timestamp"),
            ("created_at", "timestamp"),
            ("row_index", "int"),
            ("test_type", "string"),
        ]
    )
}}
