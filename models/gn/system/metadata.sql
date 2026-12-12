{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{{ config(materialized="table") }}

select '{{ gannet.get_gannet_package_version() }}' as dbt_pkg_version
