{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{{
    config(
        materialized="incremental",
        on_schema_change="append_new_columns",
        partition_by=gannet.get_partition_by(),
        full_refresh=gannet.get_config_var("gannet_full_refresh"),
        meta={
            "dedup_by_column": "id",
            "timestamp_column": "created_at",
            "prev_timestamp_column": "detected_at",
        },
        table_type=gannet.get_default_table_type(),
        incremental_strategy=gannet.get_append_only_incremental_strategy(),
        indexes=gannet.get_indexes_for_model(
            "gannet_test_results",
            [
                {"columns": ["id"]},
                {"columns": ["test_unique_id", "detected_at"]},
            ],
        ),
    )
}}

{{ gannet.empty_gannet_test_results() }}
