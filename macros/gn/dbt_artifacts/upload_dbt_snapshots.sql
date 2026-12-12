{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{%- macro upload_dbt_snapshots(should_commit=false, metadata_hashes=none) -%}
    {% set relation = gannet.get_gannet_relation("dbt_snapshots") %}
    {% if execute and relation %}
        {% set snapshots = gannet.filter_to_current_project_if_needed(
            graph.nodes.values()
            | selectattr("resource_type", "==", "snapshot")
        ) %}
        {% do gannet.upload_artifacts_to_table(
            relation,
            snapshots,
            gannet.flatten_model,
            should_commit=should_commit,
            metadata_hashes=metadata_hashes,
        ) %}
    {%- endif -%}
    {{- return("") -}}
{%- endmacro -%}
