{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro is_pii_table(flattened_test) %}
    {% set disable_samples_on_pii_tags = gannet.get_config_var(
        "disable_samples_on_pii_tags"
    ) %}
    {% if not disable_samples_on_pii_tags %} {% do return(false) %} {% endif %}

    {% set raw_pii_tags = gannet.get_config_var("pii_tags") %}
    {% if raw_pii_tags is string %} {% set pii_tags = [raw_pii_tags | lower] %}
    {% else %} {% set pii_tags = (raw_pii_tags or []) | map("lower") | list %}
    {% endif %}

    {% set raw_model_tags = gannet.insensitive_get_dict_value(
        flattened_test, "model_tags", []
    ) %}
    {% if raw_model_tags is string %} {% set model_tags = [raw_model_tags | lower] %}
    {% else %} {% set model_tags = (raw_model_tags or []) | map("lower") | list %}
    {% endif %}

    {% set intersection = gannet.lists_intersection(model_tags, pii_tags) %}
    {% set is_pii = intersection | length > 0 %}

    {% do return(is_pii) %}
{% endmacro %}
