<p align="center">
  <img src="https://raw.githubusercontent.com/gannetdata/.github/main/profile/banner.png" alt="Gannet: free, open-source observability for dbt" width="100%">
</p>

<p align="center">
  <a href="https://discord.gg/N3qVCDHfEw"><img alt="Join our Discord" src="https://img.shields.io/badge/join-Discord-5865F2?logo=discord&logoColor=white"></a>
  <img alt="License: Apache-2.0" src="https://img.shields.io/badge/license-Apache--2.0-blue">
</p>

# Gannet dbt package

Data checks that run inside your dbt project: unusual row counts, late data, changes in
columns and schema, and the tables that record each run's results.

It may fail on setups we have not tried: if it does, please
[open an issue](https://github.com/gannetdata/dbt-gannet/issues).

It is made to work with [`gannet`](https://github.com/gannetdata/gannet), a program written in Rust that reads
these tables, turns them into a report you open in your browser, and tells Slack when a test or model fails.
The package stores the results; `gannet` reads them.

## Install

1. Add the package to your project's `packages.yml`:

   ```yaml
   packages:
     - git: "https://github.com/gannetdata/dbt-gannet.git"
       revision: v0.1.0
   ```

   Or clone it beside your dbt project and use the clone:

   ```
   git clone https://github.com/gannetdata/dbt-gannet.git
   ```

   ```yaml
   packages:
     - local: ../dbt-gannet
   ```

2. Add this to your `dbt_project.yml`:

   ```yaml
   flags:
     require_explicit_package_overrides_for_builtin_materializations: false

   models:
     gannet:
       +schema: gannet
   ```

   The flag is for dbt 1.x. Without it, no sample rows of failing tests are kept. dbt 2 needs a small
   override file for that, which is not described here yet.

3. Run dbt:

   ```
   dbt deps
   dbt run --select gannet
   dbt test
   ```

4. Add a profile named `gannet` to your `profiles.yml`. Copy your own output and change only the schema (or
   dataset) to the one the package made, normally `<your schema>_gannet`.

Then make the report with `gannet`, see its [README](https://github.com/gannetdata/gannet#use-it-on-your-dbt-project).

## What it adds to your warehouse

A schema with about 30 tables and views, and a step at the start and end of every dbt run and test. It saves up
to 5 failing rows per test. To save none, set `test_sample_row_count: 0` under `vars:` in `dbt_project.yml`.

## Where it works

It works with dbt 1.x (1.0 or newer) and dbt 2. Tried so far: DuckDB and Amazon Redshift (dbt 1.x and
dbt 2), and Amazon Athena (dbt 1.x, the package only). BigQuery: the report only. Others: not tried.

## Contributing

Contributions are welcome, see the [contribution guidelines](CONTRIBUTING.md). To report a security problem, see the
[security policy](SECURITY.md).

## Licence

Apache License 2.0, see `LICENSE` and `NOTICE`.
