{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro gn_current_timestamp() -%}
    {{ adapter.dispatch("gn_current_timestamp", "gannet")() }}
{%- endmacro %}

{% macro default__gn_current_timestamp() -%}
    {% set macro = dbt.current_timestamp_backcompat or dbt_utils.current_timestamp %}
    {% if not macro %}
        {{
            exceptions.raise_compiler_error(
                "Did not find a `current_timestamp` macro."
            )
        }}
    {% endif %}
    {{ return(macro()) }}
{%- endmacro %}

{% macro databricks__gn_current_timestamp() -%}
    {% set macro = dbt.current_timestamp_backcompat or dbt_utils.current_timestamp %}
    {% if not macro %}
        {{
            exceptions.raise_compiler_error(
                "Did not find a `current_timestamp` macro."
            )
        }}
    {% endif %}
    {{ return(macro()) }}
{%- endmacro %}

{% macro spark__gn_current_timestamp() %}
    cast(current_timestamp() as timestamp)
{% endmacro %}

{% macro clickhouse__gn_current_timestamp() %} now() {% endmacro %}

{% macro gn_current_timestamp_in_utc() -%}
    {{ adapter.dispatch("gn_current_timestamp_in_utc", "gannet")() }}
{%- endmacro %}

{% macro default__gn_current_timestamp_in_utc() -%}
    {% set macro = (
        dbt.current_timestamp_in_utc_backcompat
        or dbt_utils.current_timestamp_in_utc
    ) %}
    {% if not macro %}
        {{
            exceptions.raise_compiler_error(
                "Did not find a `current_timestamp_in_utc` macro."
            )
        }}
    {% endif %}
    {{ return(macro()) }}
{%- endmacro %}

{% macro databricks__gn_current_timestamp_in_utc() -%}
    {% set macro = (
        dbt.current_timestamp_in_utc_backcompat
        or dbt_utils.current_timestamp_in_utc
    ) %}
    {% if not macro %}
        {{
            exceptions.raise_compiler_error(
                "Did not find a `current_timestamp_in_utc` macro."
            )
        }}
    {% endif %}
    {{ return(macro()) }}
{%- endmacro %}

{% macro spark__gn_current_timestamp_in_utc() %}
    cast(unix_timestamp() as timestamp)
{% endmacro %}

{% macro clickhouse__gn_current_timestamp_in_utc() %} now('UTC') {% endmacro %}

{% macro athena__gn_current_timestamp() -%} current_timestamp {%- endmacro -%}

{% macro athena__gn_current_timestamp_in_utc() -%}
    cast(current_timestamp at time zone 'utc' as timestamp)
{%- endmacro -%}

{% macro trino__gn_current_timestamp() -%} current_timestamp(6) {%- endmacro -%}

{% macro trino__gn_current_timestamp_in_utc() -%}
    cast(current_timestamp at time zone 'UTC' as timestamp(6))
{%- endmacro -%}

{% macro fabric__gn_current_timestamp() -%}
    cast(getdate() as datetime2(6))
{%- endmacro -%}

{% macro fabric__gn_current_timestamp_in_utc() -%}
    cast(sysutcdatetime() as datetime2(6))
{%- endmacro -%}

{% macro sqlserver__gn_current_timestamp() -%}
    {{ gannet.fabric__gn_current_timestamp() }}
{%- endmacro -%}

{% macro sqlserver__gn_current_timestamp_in_utc() -%}
    {{ gannet.fabric__gn_current_timestamp_in_utc() }}
{%- endmacro -%}

{% macro fabricspark__gn_current_timestamp() %}
    {{ return(gannet.spark__gn_current_timestamp()) }}
{% endmacro %}

{% macro fabricspark__gn_current_timestamp_in_utc() %}
    {{ return(gannet.spark__gn_current_timestamp_in_utc()) }}
{% endmacro %}

{% macro dremio__gn_current_timestamp() -%} current_timestamp() {%- endmacro -%}

{% macro dremio__gn_current_timestamp_in_utc() -%}
    -- Dremio CURRENT_TIMESTAMP() is always in UTC
    current_timestamp()
{%- endmacro -%}
