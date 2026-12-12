{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro create_intermediate_relation(
    base_relation, rows, temporary, like_columns=none
) %}
    {% set int_relation = gannet.gn_make_intermediate_relation(base_relation) %}

    {# It seems that in dbt-fusion we fail in case the database/schema are None and not passed explicitly
       through the "path" param (happens in temp tables for some adapters). 
       So to be safe, we just pass all of them explicitly. #}
    {% set int_relation = int_relation.incorporate(
        type="table",
        path={
            "database": int_relation.database,
            "schema": int_relation.schema,
            "table": int_relation.identifier,
        },
    ) %}

    {% if not gannet.has_temp_table_support() %}
        {% set temporary = false %}
    {% endif %}

    {% do gannet.create_table_like(
        int_relation, base_relation, temporary, like_columns
    ) %}
    {% do gannet.insert_rows(
        int_relation,
        rows,
        should_commit=false,
        chunk_size=gannet.get_config_var("dbt_artifacts_chunk_size"),
    ) %}
    {% do return(int_relation) %}
{% endmacro %}

{% macro gn_make_intermediate_relation(base_relation) %}
    {% do return(
        adapter.dispatch("gn_make_intermediate_relation", "gannet")(
            base_relation
        )
    ) %}
{% endmacro %}

{% macro default__gn_make_intermediate_relation(base_relation) %}
    {% do return(gannet.make_temp_table_relation(base_relation)) %}
{% endmacro %}

{% macro redshift__gn_make_intermediate_relation(base_relation) %}
    {% if gannet.is_dbt_fusion() %}
        {# Workaround for dbt-fusion temp table metadata bug - create regular relations
           with explicit schema/database instead of temp relations #}
        {% set tmp_identifier = gannet.table_name_with_suffix(
            base_relation.identifier,
            gannet.get_timestamped_table_suffix(),
        ) %}
        {% set tmp_relation = api.Relation.create(
            identifier=tmp_identifier,
            schema=base_relation.schema,
            database=base_relation.database,
            type="table",
        ) %}
        {% do return(tmp_relation) %}
    {% else %} {% do return(gannet.make_temp_table_relation(base_relation)) %}
    {% endif %}
{% endmacro %}

{% macro databricks__gn_make_intermediate_relation(base_relation) %}
    {% set tmp_identifier = gannet.table_name_with_suffix(
        base_relation.identifier, gannet.get_timestamped_table_suffix()
    ) %}
    {% set tmp_relation = api.Relation.create(
        identifier=tmp_identifier,
        schema=base_relation.schema,
        database=base_relation.database,
        type="table",
    ) %}
    {% do return(tmp_relation) %}
{% endmacro %}

{% macro duckdb__gn_make_intermediate_relation(base_relation) %}
    {% do return(gannet.redshift__gn_make_intermediate_relation(base_relation)) %}
{% endmacro %}
