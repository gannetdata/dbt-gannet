{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{# Same as dateadd, but supports timestamps as well and not just dates #}
{% macro gn_timeadd(date_part, number, timestamp_expression) -%}
    {{
        return(
            adapter.dispatch("gn_timeadd", "gannet")(
                date_part, number, timestamp_expression
            )
        )
    }}
{%- endmacro %}

{# Snowflake #}
{% macro default__gn_timeadd(date_part, number, timestamp_expression) %}
    dateadd(
        {{ date_part }},
        {{ gannet.gn_cast_as_int(number) }},
        {{ gannet.gn_cast_as_timestamp(timestamp_expression) }}
    )
{% endmacro %}

{% macro bigquery__gn_timeadd(date_part, number, timestamp_expression) %}
    {%- if date_part | lower in ["second", "minute", "hour", "day"] %}
        timestamp_add(
            {{ gannet.gn_cast_as_timestamp(timestamp_expression) }},
            interval {{ gannet.gn_cast_as_int(number) }} {{ date_part }}
        )
    {%- elif date_part | lower in ["week", "month", "quarter", "year"] %}
        date_add(
            {{ gannet.gn_cast_as_date(timestamp_expression) }},
            interval {{ gannet.gn_cast_as_int(number) }} {{ date_part }}
        )
    {%- else %}
        {{
            exceptions.raise_compiler_error(
                "Unsupported date_part in gn_timeadd: ".format(date_part)
            )
        }}
    {%- endif %}
{% endmacro %}

{% macro postgres__gn_timeadd(date_part, number, timestamp_expression) %}
    {{ gannet.gn_cast_as_timestamp(timestamp_expression) }}
    + {{ gannet.gn_cast_as_int(number) }} * interval '1 {{ date_part }}'
{% endmacro %}

{% macro vertica__gn_timeadd(date_part, number, timestamp_expression) %}
    timestampadd(
        {{ date_part | upper }},
        {{ gannet.gn_cast_as_int(number) }},
        {{ gannet.gn_cast_as_timestamp(timestamp_expression) }}
    )
{% endmacro %}

{% macro redshift__gn_timeadd(date_part, number, timestamp_expression) %}
    dateadd(
        {{ date_part }},
        {{ gannet.gn_cast_as_int(number) }},
        {{ gannet.gn_cast_as_timestamp(timestamp_expression) }}
    )
{% endmacro %}

{% macro athena__gn_timeadd(date_part, number, timestamp_expression) %}
    date_add(
        '{{ date_part }}',
        {{ gannet.gn_cast_as_int(number) }},
        {{ gannet.gn_cast_as_timestamp(timestamp_expression) }}
    )
{% endmacro %}

{% macro trino__gn_timeadd(date_part, number, timestamp_expression) %}
    date_add(
        '{{ date_part }}',
        {{ gannet.gn_cast_as_int(number) }},
        {{ gannet.gn_cast_as_timestamp(timestamp_expression) }}
    )
{% endmacro %}

{% macro duckdb__gn_timeadd(date_part, number, timestamp_expression) %}
    {{ gannet.gn_cast_as_timestamp(timestamp_expression) }}
    + {{ gannet.gn_cast_as_int(number) }} * interval '1 {{ date_part }}'
{% endmacro %}

{% macro fabric__gn_timeadd(date_part, number, timestamp_expression) %}
    dateadd(
        {{ date_part }},
        {{ gannet.gn_cast_as_int(number) }},
        {{ gannet.gn_cast_as_timestamp(timestamp_expression) }}
    )
{% endmacro %}

{% macro sqlserver__gn_timeadd(date_part, number, timestamp_expression) %}
    {{ gannet.fabric__gn_timeadd(date_part, number, timestamp_expression) }}
{% endmacro %}

{% macro dremio__gn_timeadd(date_part, number, timestamp_expression) %}
    timestampadd(
        {{ date_part }},
        {{ gannet.gn_cast_as_int(number) }},
        {{ gannet.gn_cast_as_timestamp(timestamp_expression) }}
    )
{% endmacro %}
