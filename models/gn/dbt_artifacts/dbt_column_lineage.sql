{# Added by Gannet Observability. One row for each column link that dbt v2 found:
   the column, the column it is built from, and how. `gannet run-operation upload-column-lineage` fills it,
   replacing what was there. #}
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
            ("parent_unique_id", "string"),
            ("parent_column_name", "string"),
            ("evolution", "string"),
            ("created_at", "timestamp"),
        ]
    )
}}
