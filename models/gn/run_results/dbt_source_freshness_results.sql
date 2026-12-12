{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{{
    config(
        materialized="incremental",
        on_schema_change="append_new_columns",
        full_refresh=gannet.get_config_var("gannet_full_refresh"),
        meta={
            "dedup_by_column": "source_freshness_execution_id",
            "timestamp_column": "created_at",
            "prev_timestamp_column": "generated_at",
        },
        table_type=gannet.get_default_table_type(),
        incremental_strategy=gannet.get_append_only_incremental_strategy(),
        indexes=gannet.get_indexes_for_model(
            "dbt_source_freshness_results",
            [
                {"columns": ["unique_id", "created_at"]},
                {"columns": ["source_freshness_execution_id"]},
            ],
        ),
    )
}}

{{ gannet.empty_dbt_source_freshness_results() }}
