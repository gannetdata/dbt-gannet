{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% test exposure_schema_validity(model, exposures, node, columns) %}
    {{ config(tags=["gannet-tests"]) }}
    {%- if not execute or not gannet.is_test_command() or not gannet.is_gannet_enabled() -%}
        {%- do return(none) -%}
    {%- endif -%}

    {%- set test_model = gannet.get_test_model() -%}
    {%- set base_node = test_model["attached_node"] -%}

    {# Parameters used only for dependency injection in integration tests #}
    {%- set node = node or base_node -%}
    {%- set exposures = (exposures or graph.exposures).values() -%}

    {%- set model_relation = gannet.get_model_relation_for_test(
        model, gannet.get_test_model()
    ) -%}
    {%- set full_table_name = gannet.relation_to_full_name(model_relation) -%}
    {{- gannet.test_log("start", full_table_name, "exposure validation") -}}

    {%- set matching_exposures = [] -%}

    {%- for exposure in exposures -%}
        {%- if node in exposure.depends_on.nodes -%}
            {%- do matching_exposures.append(exposure) -%}
        {%- endif -%}
    {%- endfor -%}

    {%- set invalid_exposures = [] -%}
    {%- if matching_exposures | length > 0 -%}
        {%- set columns = columns or adapter.get_columns_in_relation(model) -%}
        {%- set columns_dict = {} -%}
        {%- for column in columns -%}
            {%- do columns_dict.update(
                {
                    column["name"].strip('"').strip("'")
                    | upper: gannet.normalize_data_type(
                        gannet.get_column_data_type(column)
                    )
                }
            ) -%}
        {%- endfor -%}
        {%- for exposure in matching_exposures -%}
            {%- set meta = gannet.get_node_meta(exposure) -%}
            {%- if (meta["referenced_columns"] or none) is iterable -%}
                {%- for exposure_column in meta["referenced_columns"] -%}
                    {#
                        Each column in 'referenced_columns' has the following property:

                        'column_name'

                        Optionally, you can specify the following properties:

                        'data_type' - the specific data type of the column

                        'node' - the ref to the source node of the specific column used in the exposure

                    #}
                    {%- if matching_exposures | length > 1 and "node" not in exposure_column -%}
                        {%- do gannet.gn_log_warning(
                            "missing node property for the exposure: "
                            ~ exposure["name"]
                            ~ " which not the only exposure depending on "
                            ~ model
                            ~ ", We're not able to verify the column level dependencies of this exposure"
                        ) -%}
                    {%- elif matching_exposures | length == 1 or (
                        context["render"](
                            gannet.get_rendered_ref(
                                (exposure_column["node"] or "")
                            )
                        )
                        == context["render"](model | lower)
                    ) -%}
                        {%- if exposure_column[
                            "column_name"
                        ] | upper not in columns_dict.keys() -%}
                            {%- do invalid_exposures.append(
                                {
                                    "exposure": exposure["name"],
                                    "url": exposure["url"],
                                    "error": exposure_column["column_name"]
                                    ~ " column missing in the model",
                                }
                            ) -%}
                            {%- elif (
                                exposure_column["data_type"] or ""
                            ) != "" and exposure_column[
                                "data_type"
                            ] != columns_dict[
                                exposure_column["column_name"] | upper
                            ] -%}
                            {%- do invalid_exposures.append(
                                {
                                    "exposure": exposure["name"],
                                    "url": exposure["url"],
                                    "error": "different data type for the column "
                                    ~ exposure_column["column_name"]
                                    ~ " "
                                    ~ exposure_column["data_type"]
                                    ~ " vs "
                                    ~ columns_dict[
                                        exposure_column["column_name"]
                                        | upper
                                    ],
                                }
                            ) -%}
                        {%- endif -%}
                    {%- endif -%}
                {%- endfor -%}
            {%- else -%}
                {%- do gannet.gn_log_warning(
                    "missing meta property for the exposure: "
                    ~ exposure["name"]
                    ~ ", We're not able to verify the column level dependencies of this exposure"
                ) -%}
            {%- endif -%}
        {%- endfor -%}
        {%- if invalid_exposures | length > 0 -%}
            {%- for invalid_exposure in invalid_exposures %}
                {{ 'UNION ALL ' if not loop.first }}
                select
                    '{{ invalid_exposure["exposure"] }}' as exposure,
                    '{{ invalid_exposure["url"] }}' as url,
                    '{{ invalid_exposure["error"] }}' as error
            {%- endfor -%}
        {%- else -%} {{ gannet.no_results_query() }}
        {%- endif -%}
    {%- else -%} {{ gannet.no_results_query() }}

    {%- endif -%}
    {{ gannet.test_log("end", full_table_name, "exposure validation") }}

    {%- do gannet.store_exposure_schema_validity_results(invalid_exposures) -%}
{% endtest %}

{% macro store_exposure_schema_validity_results(invalid_exposures) %}
    {% set flattened_test = gannet.flatten_test(gannet.get_test_model()) %}
    {% set gannet_test_results_row = gannet.get_dbt_test_result_row(
        flattened_test, invalid_exposures or []
    ) %}
    {% do gannet.cache_gannet_test_results_rows(
        [gannet_test_results_row]
    ) %}
{% endmacro %}
