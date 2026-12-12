{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{{
    config(
        materialized="incremental",
        on_schema_change="append_new_columns",
        indexes=gannet.get_indexes_for_model(
            "data_monitoring_metrics",
            [
                {"columns": ["full_table_name", "column_name", "metric_name"]},
            ],
        ),
        full_refresh=gannet.get_config_var("gannet_full_refresh"),
        meta={
            "dedup_by_column": "id",
            "timestamp_column": "created_at",
            "prev_timestamp_column": "updated_at",
        },
        partition_by=gannet.get_partition_by(column="bucket_end"),
        cluster_by=gannet.get_cluster_by(
            columns=["full_table_name", "metric_name"]
        ),
        table_type=gannet.get_default_table_type(),
        incremental_strategy=gannet.get_append_only_incremental_strategy(),
    )
}}

{{ gannet.empty_data_monitoring_metrics() }}
