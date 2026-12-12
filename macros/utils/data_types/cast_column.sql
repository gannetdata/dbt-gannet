{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{%- macro gn_cast_as_timestamp(timestamp_field) -%}
    {{
        return(
            adapter.dispatch("gn_cast_as_timestamp", "gannet")(timestamp_field)
        )
    }}
{%- endmacro -%}

{%- macro default__gn_cast_as_timestamp(timestamp_field) -%}
    cast({{ timestamp_field }} as {{ gannet.gn_type_timestamp() }})
{%- endmacro -%}

{#
  BigQuery's TIMESTAMP type only supports microsecond precision (6 fractional digits).
  Some runtimes (e.g. dbt-fusion, dbt-core 1.11) wrote nanosecond-precision strings like
  '2026-04-03T10:50:50.961498756Z' into Gannet's metadata tables, which fail
  to cast. When bigquery_truncate_nanosecond_timestamps is enabled, sub-microsecond
  fractional digits are truncated before casting.
  The string round trip prevents partition pruning on the casted column, so disable the var
  once old rows are out of range or fixed with fix_nanosecond_timing_values.
  New rows are truncated on upload (truncate_to_microseconds).
  Off by default in Gannet: a new install has no old rows. Turn it on only if a text
  time column of your own has more than 6 decimals.
#}
{%- macro bigquery__gn_cast_as_timestamp(timestamp_field) -%}
    {%- if gannet.get_config_var("bigquery_truncate_nanosecond_timestamps") -%}
        cast(
            regexp_replace(
                cast({{ timestamp_field }} as {{ gannet.gn_type_string() }}),
                r'(\.\d{6})\d+',
                r'\1'
            ) as {{ gannet.gn_type_timestamp() }}
        )
    {%- else -%} {{ gannet.default__gn_cast_as_timestamp(timestamp_field) }}
    {%- endif -%}
{%- endmacro -%}

{# Athena and Trino needs explicit conversion for ISO8601 timestamps used in buckets_cte #}
{%- macro athena__gn_cast_as_timestamp(timestamp_field) -%}
    coalesce(
        try_cast({{ timestamp_field }} as {{ gannet.gn_type_timestamp() }}),
        cast(
            from_iso8601_timestamp(
                cast({{ timestamp_field }} as {{ gannet.gn_type_string() }})
            ) as {{ gannet.gn_type_timestamp() }}
        )
    )
{%- endmacro -%}

{%- macro trino__gn_cast_as_timestamp(timestamp_field) -%}
    coalesce(
        try_cast({{ timestamp_field }} as {{ gannet.gn_type_timestamp() }}),
        cast(
            from_iso8601_timestamp(
                cast({{ timestamp_field }} as {{ gannet.gn_type_string() }})
            ) as {{ gannet.gn_type_timestamp() }}
        )
    )
{%- endmacro -%}

-- fmt: off
{%- macro clickhouse__gn_cast_as_timestamp(timestamp_field) -%}
    coalesce(
        parseDateTimeBestEffortOrNull(toString({{ timestamp_field }}), 'UTC'),
        toDateTime('1970-01-01 00:00:00', 'UTC')
    )
{%- endmacro -%}
-- fmt: on

{#
  Dremio's Gandiva (Arrow execution engine) cannot parse ISO 8601 timestamps:
  1. The 'T' date-time separator is not recognized (needs space)
  2. Sub-millisecond precision causes overflow
  3. The 'Z' UTC timezone suffix is rejected as an unknown zone
  This normalizes '2024-01-15T12:30:00.123456Z' to '2024-01-15 12:30:00.123'.
  Three separate REGEXP_REPLACE calls are needed because each has a different
  replacement pattern (space, truncation, removal) that can't be combined into one.
#}
{%- macro dremio__gn_cast_as_timestamp(timestamp_field) -%}
    cast(
        regexp_replace(
            regexp_replace(
                regexp_replace(
                    cast({{ timestamp_field }} as {{ gannet.gn_type_string() }}),
                    '(\d)T(\d)',
                    '$1 $2'
                ),
                '(\.\d{3})\d+',
                '$1'
            ),
            'Z$',
            ''
        ) as {{ gannet.gn_type_timestamp() }}
    )
{%- endmacro -%}

{%- macro gn_cast_as_float(column) -%}
    cast({{ column }} as {{ gannet.gn_type_float() }})
{%- endmacro -%}

{%- macro gn_cast_as_numeric(column) -%}
    cast({{ column }} as {{ gannet.gn_type_numeric() }})
{%- endmacro -%}

{%- macro gn_cast_as_int(column) -%}
    cast({{ column }} as {{ gannet.gn_type_int() }})
{%- endmacro -%}

{%- macro gn_cast_as_string(column) -%}
    cast({{ column }} as {{ gannet.gn_type_string() }})
{%- endmacro -%}

{%- macro gn_cast_as_long_string(column) -%}
    cast({{ column }} as {{ gannet.gn_type_long_string() }})
{%- endmacro -%}

{%- macro gn_cast_as_bool(column) -%}
    cast({{ column }} as {{ gannet.gn_type_bool() }})
{%- endmacro -%}

{%- macro const_as_string(string) -%}
    cast('{{ string }}' as {{ gannet.gn_type_string() }})
{%- endmacro -%}

{%- macro gn_cast_as_date(timestamp_field) -%}
    {{ return(adapter.dispatch("gn_cast_as_date", "gannet")(timestamp_field)) }}
{%- endmacro -%}

{%- macro default__gn_cast_as_date(timestamp_field) -%}
    cast({{ timestamp_field }} as {{ gannet.gn_type_date() }})
{%- endmacro -%}

{# Bigquery (for some reason that is beyond me) can't cast a string as date if it's in timestamp format #}
{%- macro bigquery__gn_cast_as_date(timestamp_field) -%}
    cast(
        {{ gannet.gn_cast_as_timestamp(timestamp_field) }}
        as {{ gannet.gn_type_date() }}
    )
{%- endmacro -%}

{# Athena and Trino needs explicit conversion for ISO8601 timestamps used in buckets_cte #}
{%- macro athena__gn_cast_as_date(timestamp_field) -%}
    coalesce(
        try_cast({{ timestamp_field }} as {{ gannet.gn_type_date() }}),
        cast(
            from_iso8601_timestamp(
                cast({{ timestamp_field }} as {{ gannet.gn_type_string() }})
            ) as {{ gannet.gn_type_date() }}
        )
    )
{%- endmacro -%}

{%- macro trino__gn_cast_as_date(timestamp_field) -%}
    coalesce(
        try_cast({{ timestamp_field }} as {{ gannet.gn_type_date() }}),
        cast(
            from_iso8601_timestamp(
                cast({{ timestamp_field }} as {{ gannet.gn_type_string() }})
            ) as {{ gannet.gn_type_date() }}
        )
    )
{%- endmacro -%}

{%- macro dremio__gn_cast_as_date(timestamp_field) -%}
    cast({{ timestamp_field }} as {{ gannet.gn_type_date() }})
{%- endmacro -%}


{%- macro const_as_text(string) -%}
    {{ return(adapter.dispatch("const_as_text", "gannet")(string)) }}
{%- endmacro -%}

{%- macro default__const_as_text(string) -%}
    {{ gannet.const_as_string(string) }}
{%- endmacro -%}

{%- macro redshift__const_as_text(string) -%} '{{ string }}'::text {%- endmacro -%}
