{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{{
    config(
        materialized="incremental",
        transient=False,
        unique_key="invocation_id",
        on_schema_change="append_new_columns",
        partition_by=gannet.get_partition_by(),
        full_refresh=gannet.get_config_var("gannet_full_refresh"),
        meta={
            "timestamp_column": "created_at",
            "prev_timestamp_column": "generated_at",
        },
        table_type=gannet.get_default_table_type(),
        incremental_strategy=gannet.get_default_incremental_strategy(),
    )
}}

{{ gannet.get_dbt_invocations_empty_table_query() }}
