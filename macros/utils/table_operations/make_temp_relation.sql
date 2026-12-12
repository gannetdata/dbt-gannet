{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% macro gn_make_temp_relation(base_relation, suffix=none) %}
    {% do return(
        adapter.dispatch("gn_make_temp_relation", "gannet")(
            base_relation, suffix
        )
    ) %}
{% endmacro %}

{% macro default__gn_make_temp_relation(base_relation, suffix) %}
    {% do return(dbt.make_temp_relation(base_relation, suffix)) %}
{% endmacro %}

{% macro fabric__gn_make_temp_relation(base_relation, suffix) %}
    {#
        In some contexts (notably test materializations), callers may pass the dbt node
        (a dict) rather than a Relation. dbt.make_temp_relation expects a Relation and
        will fail with "dict object has no attribute incorporate".

        For Fabric / T-SQL, we can safely create a regular table relation in the active
        target schema and treat it as our "temp" relation.
    #}
    {% if not suffix %}
        {% set suffix = gannet.get_timestamped_table_suffix() %}
    {% endif %}

    {% if base_relation is mapping %}
        {# Prefer the Gannet package schema, which we know exists in the project. #}
        {% set package_database, package_schema = (
            gannet.get_package_database_and_schema()
        ) %}

        {% set base_identifier = (
            base_relation.get("alias")
            or base_relation.get("name")
            or "gn_tmp"
        ) %}
        {% set tmp_identifier = gannet.table_name_with_suffix(
            base_identifier, suffix
        ) %}
        {% set tmp_relation = api.Relation.create(
            database=package_database
            or base_relation.get("database")
            or target.database,
            schema=package_schema
            or base_relation.get("schema")
            or target.schema,
            identifier=tmp_identifier,
            type="table",
        ) %}
        {% do return(tmp_relation) %}
    {% endif %}

    {% do return(dbt.make_temp_relation(base_relation, suffix)) %}
{% endmacro %}

{% macro sqlserver__gn_make_temp_relation(base_relation, suffix) %}
    {% do return(gannet.fabric__gn_make_temp_relation(base_relation, suffix)) %}
{% endmacro %}

{% macro spark__gn_make_temp_relation(base_relation, suffix) %}
    {% set tmp_identifier = gannet.table_name_with_suffix(
        base_relation.identifier, suffix
    ) %}
    {% set tmp_relation = base_relation.incorporate(
        path={"schema": none, "identifier": tmp_identifier}
    ) -%}

    {% do return(tmp_relation) %}
{% endmacro %}

{% macro fabricspark__gn_make_temp_relation(base_relation, suffix) %}
    {{ return(gannet.spark__gn_make_temp_relation(base_relation, suffix)) }}
{% endmacro %}

{% macro redshift__gn_make_temp_relation(base_relation, suffix) %}
    {% if gannet.is_dbt_fusion() %}
        {# Workaround for dbt-fusion temp table metadata bug - create regular relations
           with explicit schema/database instead of temp relations #}
        {% set tmp_identifier = gannet.table_name_with_suffix(
            base_relation.identifier, suffix
        ) %}
        {% set tmp_relation = api.Relation.create(
            identifier=tmp_identifier,
            schema=base_relation.schema,
            database=base_relation.database,
            type="table",
        ) %}
        {% do return(tmp_relation) %}
    {% else %} {% do return(dbt.make_temp_relation(base_relation, suffix)) %}
    {% endif %}
{% endmacro %}

{% macro databricks__gn_make_temp_relation(base_relation, suffix) %}
    {% set tmp_identifier = gannet.table_name_with_suffix(
        base_relation.identifier, suffix
    ) %}
    {% if gannet.is_dbt_fusion() %}
        {# In dbt-fusion, the view will be created as non-temporary. Therefore, we need the relation to include database and schema.
           So we use the same ones as the original relation and just change the identifier. #}
        {% set tmp_relation = base_relation.incorporate(
            path={"identifier": tmp_identifier}, type="view"
        ) %}
    {% else %}
        {% set tmp_relation = api.Relation.create(
            identifier=tmp_identifier, type="view"
        ) %}
    {% endif %}
    {% do return(tmp_relation) %}
{% endmacro %}

{% macro dremio__gn_make_temp_relation(base_relation, suffix) %}
    {% set base_relation_with_type = base_relation.incorporate(type="table") %}
    {% do return(dbt.make_temp_relation(base_relation_with_type, suffix)) %}
{% endmacro %}

-- - VIEWS
{% macro make_temp_view_relation(base_relation, suffix=none) %}
    {% if not suffix %}
        {% set suffix = gannet.get_timestamped_table_suffix() %}
    {% endif %}

    {% do return(gannet.gn_make_temp_relation(base_relation, suffix)) %}
{% endmacro %}


-- - TABLES
{% macro make_temp_table_relation(base_relation, suffix=none) %}
    {% if not suffix %}
        {% set suffix = gannet.get_timestamped_table_suffix() %}
    {% endif %}

    {% do return(
        adapter.dispatch("make_temp_table_relation", "gannet")(
            base_relation, suffix
        )
    ) %}
{% endmacro %}

{% macro default__make_temp_table_relation(base_relation, suffix) %}
    {% do return(gannet.gn_make_temp_relation(base_relation, suffix)) %}
{% endmacro %}

{% macro clickhouse__make_temp_table_relation(base_relation, suffix) %}
    {% set tmp_identifier = gannet.table_name_with_suffix(
        base_relation.identifier, suffix
    ) %}
    {% set tmp_relation = api.Relation.create(
        identifier=tmp_identifier,
        schema=base_relation.schema,
        database=base_relation.database,
        type="table",
        can_on_cluster=base_relation.can_on_cluster,
        can_exchange=base_relation.can_exchange,
    ) %}
    {% do return(tmp_relation) %}
{% endmacro %}

{% macro duckdb__gn_make_temp_relation(base_relation, suffix) %}
    {% do return(gannet.redshift__gn_make_temp_relation(base_relation, suffix)) %}
{% endmacro %}
