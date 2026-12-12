{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro flatten_node(node_dict) %}
    {% set resource_type = node_dict.get("resource_type") %}
    {% set flatten_func = {
        "model": gannet.flatten_model,
        "snapshot": gannet.flatten_model,
        "source": gannet.flatten_source,
        "seed": gannet.flatten_seed,
        "test": gannet.flatten_test,
        "group": gannet.flatten_group,
        "metric": gannet.flatten_metric,
        "exposure": gannet.flatten_exposure,
    }.get(resource_type) %}

    {% if not flatten_func %}
        {% do exceptions.raise_compiler_error(
            "Unknown resource type: " ~ resource_type
        ) %}
    {% endif %}

    {% do return(flatten_func(node_dict)) %}
{% endmacro %}
