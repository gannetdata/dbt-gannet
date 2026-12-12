{# Added by Gannet Observability. One row for each column that dbt v2 found in the project's models,
   seeds, snapshots and sources, with its type. `dbt_columns` holds only the columns written in yml.
   `gannet run-operation upload-column-lineage` fills it, replacing what was there. #}
{{
    config(
        materialized="incremental",
        on_schema_change="append_new_columns",
        full_refresh=gannet.get_config_var("gannet_full_refresh"),
        table_type=gannet.get_default_table_type(),
        incremental_strategy=gannet.get_append_only_incremental_strategy(),
    )
}}

{{
    gannet.empty_table(
        [
            ("unique_id", "string"),
            ("column_name", "string"),
            ("column_index", "int"),
            ("data_type", "string"),
            ("created_at", "timestamp"),
        ]
    )
}}
