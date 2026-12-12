{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{{
    config(
        materialized="incremental",
        transient=False,
        post_hook="{{ gannet.upload_dbt_exposures() }}",
        unique_key="unique_id",
        on_schema_change="sync_all_columns",
        full_refresh=gannet.get_config_var("gannet_full_refresh"),
        table_type=gannet.get_default_table_type(),
        incremental_strategy=gannet.get_default_incremental_strategy(),
    )
}}

{{ gannet.get_dbt_exposures_empty_table_query() }}
