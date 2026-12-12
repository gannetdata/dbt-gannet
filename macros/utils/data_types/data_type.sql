{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro is_primitive(val) %}
    {% do return(val is none or val is boolean or val is number or val is string) %}
{% endmacro %}

{%- macro gn_type_bool() -%}
    {{ return(adapter.dispatch("gn_type_bool", "gannet")()) }}
{%- endmacro -%}

{% macro default__gn_type_bool() %} {% do return("boolean") %} {% endmacro %}

{% macro bigquery__gn_type_bool() %} {% do return("BOOL") %} {% endmacro %}

{% macro fabric__gn_type_bool() %} {% do return("bit") %} {% endmacro %}

{% macro sqlserver__gn_type_bool() %}
    {% do return(gannet.fabric__gn_type_bool()) %}
{% endmacro %}


{%- macro gn_type_string() -%}
    {{ return(adapter.dispatch("gn_type_string", "gannet")()) }}
{%- endmacro -%}

{% macro default__gn_type_string() %}
    {# Redshift #}
    {% do return("varchar(4096)") %}
{% endmacro %}

{% macro postgres__gn_type_string() %}
    {% if var("sync", false) %} {% do return("text") %}
    {% else %} {% do return("varchar(4096)") %}
    {% endif %}
{% endmacro %}

{% macro clickhouse__gn_type_string() %} {% do return("String") %} {% endmacro %}

{% macro snowflake__gn_type_string() %}
    {# Default max varchar size in Snowflake is 16MB #}
    {% do return("varchar") %}
{% endmacro %}

{% macro bigquery__gn_type_string() %}
    {# Default max string size in Bigquery is 65K #}
    {% do return("string") %}
{% endmacro %}

{% macro spark__gn_type_string() %} {% do return("string") %} {% endmacro %}

{% macro fabricspark__gn_type_string() %}
    {{ return(gannet.spark__gn_type_string()) }}
{% endmacro %}

{% macro athena__gn_type_string() %} {% do return("varchar") %} {% endmacro %}

{% macro trino__gn_type_string() %} {% do return("varchar") %} {% endmacro %}

{% macro fabric__gn_type_string() %} {% do return("varchar(4096)") %} {% endmacro %}

{% macro sqlserver__gn_type_string() %}
    {% do return(gannet.fabric__gn_type_string()) %}
{% endmacro %}

{% macro vertica__gn_type_string() %} {% do return("varchar(16000)") %} {% endmacro %}


{%- macro gn_type_long_string() -%}
    {{ return(adapter.dispatch("gn_type_long_string", "gannet")()) }}
{%- endmacro -%}

{%- macro default__gn_type_long_string() -%}
    {# Snowflake, Bigquery, Databricks #}
    {% do return(gannet.gn_type_string()) %}
{%- endmacro -%}

{%- macro redshift__gn_type_long_string() -%}
    {% set long_string = (
        "varchar(" ~ gannet.get_config_var("long_string_size") ~ ")"
    ) %}
    {{ return(long_string) }}
{%- endmacro -%}

{%- macro postgres__gn_type_long_string() -%}
    {% set long_string = "text" %} {{ return(long_string) }}
{%- endmacro -%}

{#- Vertica note: gn_type_string uses varchar(16000) because Vertica's
    lower()/upper() double the byte-length.  16000 * 2 = 32000, safely
    under the 65000 octet limit even when the function is applied twice
    (e.g. lower(lower(col)) in nested subqueries). -#}
{%- macro vertica__gn_type_long_string() -%}
    {% do return("varchar(32000)") %}
{%- endmacro -%}

{#- T-SQL: varchar(4096) is too small for compiled query text.
    Use varchar(max) which supports up to 2 GB. -#}
{%- macro fabric__gn_type_long_string() -%}
    {% do return("varchar(max)") %}
{%- endmacro -%}

{% macro sqlserver__gn_type_long_string() %}
    {% do return(gannet.fabric__gn_type_long_string()) %}
{% endmacro %}


{% macro gn_type_bigint() %}
    {% set macro = dbt.type_bigint or dbt_utils.type_bigint %}
    {% if not macro %}
        {{ exceptions.raise_compiler_error("Did not find a `type_bigint` macro.") }}
    {% endif %}
    {{ return(macro()) }}
{% endmacro %}


{% macro gn_type_float() %}
    {% set macro = dbt.type_float or dbt_utils.type_float %}
    {% if not macro %}
        {{ exceptions.raise_compiler_error("Did not find a `type_float` macro.") }}
    {% endif %}
    {{ return(macro()) }}
{% endmacro %}


{% macro gn_type_int() %}
    {% set macro = dbt.type_int or dbt_utils.type_int %}
    {% if not macro %}
        {{ exceptions.raise_compiler_error("Did not find a `type_int` macro.") }}
    {% endif %}
    {{ return(macro()) }}
{% endmacro %}


{% macro gn_type_timestamp() %}
    {{ return(adapter.dispatch("gn_type_timestamp", "gannet")()) }}
{% endmacro %}

{% macro default__gn_type_timestamp() %}
    {% set macro = dbt.type_timestamp or dbt_utils.type_timestamp %}
    {% if not macro %}
        {{ exceptions.raise_compiler_error("Did not find a `type_timestamp` macro.") }}
    {% endif %}
    {{ return(macro()) }}
{% endmacro %}


{% macro gn_type_numeric() %}
    {% set macro = dbt.type_numeric or dbt_utils.type_numeric %}
    {% if not macro %}
        {{ exceptions.raise_compiler_error("Did not find a `type_numeric` macro.") }}
    {% endif %}
    {{ return(macro()) }}
{% endmacro %}


{% macro gn_type_date() %}
    {{ return(adapter.dispatch("gn_type_date", "gannet")()) }}
{% endmacro %}

{% macro default__gn_type_date() %} date {% endmacro %}

{% macro athena__gn_type_timestamp() %}
    {%- set config = model.get("config", {}) -%}
    {%- set table_type = config.get("table_type", "hive") -%}
    {%- if table_type == "iceberg" -%} timestamp(6)
    {%- else -%} timestamp
    {%- endif -%}
{% endmacro %}

{% macro trino__gn_type_timestamp() %} timestamp(6) {% endmacro %}

{% macro dremio__gn_type_timestamp() %} timestamp {% endmacro %}

{% macro fabric__gn_type_timestamp() %} datetime2(6) {% endmacro %}

{% macro sqlserver__gn_type_timestamp() %}
    {{ gannet.fabric__gn_type_timestamp() }}
{% endmacro %}

{% macro fabricspark__gn_type_bool() %}
    {{ return(gannet.default__gn_type_bool()) }}
{% endmacro %}

{% macro fabricspark__gn_type_timestamp() %}
    {{ return(gannet.default__gn_type_timestamp()) }}
{% endmacro %}
