{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro generate_gannet_cli_profile(method=none) %}
  {% set profile_parameters = gannet.generate_gannet_profile_args(method) %}
  {% if profile_parameters is string %}
    {% set profile = profile_parameters %}
  {% else %}
    {% set profile = gannet.cli_profile_from_parameters(profile_parameters)%}
  {% endif %}
  {{ log('\n' ~ profile, info=True) }}
{% endmacro %}

{% macro cli_profile_from_parameters(parameters) %}
gannet:
  outputs:
    default:
      {% for parameter in parameters -%}
      {%- set key = parameter["name"] -%}
      {%- set value = parameter["value"] -%}
      {%- if value is string -%}
        {%- set value = '"' ~ value ~ '"' -%}
      {%- endif -%}
      {{ key }}: {{ value }}{% if parameter["comment"] %}  # {{ parameter["comment"] }}{% endif %}
      {% endfor -%}
{% endmacro %}
