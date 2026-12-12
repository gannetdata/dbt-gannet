# Contribution guidelines

This is how to work on the Gannet dbt package. To work on the program, `gannet`, see
[its contribution guidelines](https://github.com/gannetdata/gannet/blob/main/CONTRIBUTING.md).

## Getting started

### 1. Clone the repository

```
git clone https://github.com/gannetdata/dbt-gannet.git
```

### 2. Point your dbt project at your copy, in `packages.yml`

```yaml
packages:
  - local: /path/to/dbt-gannet
```

### 3. Install it

```
dbt deps
```

Your dbt project now runs the code in your copy.

## First contributions

If you are looking for something to do, browse the [issues](https://github.com/gannetdata/dbt-gannet/issues),
especially these:

- [good first issue](https://github.com/gannetdata/dbt-gannet/labels/good%20first%20issue)
- [help wanted](https://github.com/gannetdata/dbt-gannet/labels/help%20wanted)
- [documentation](https://github.com/gannetdata/dbt-gannet/labels/documentation)

You don't need to ask before working on one of them. If you get stuck, comment on the issue and say what you tried
and where you looked, or ask in [Discussions](https://github.com/gannetdata/dbt-gannet/discussions) or on
[Discord](https://discord.gg/N3qVCDHfEw).

## Sending changes

We use the usual GitHub [pull request](https://docs.github.com/pull-requests) flow. If the change is a big one, open
an issue first and say what you plan, so we can talk about it before you spend the time.

A good pull request does one thing and says what it is for and why it is right.

## Testing a change

There are no automated tests in this repository yet. Please run your change on the warehouse you use, and say in the
pull request which warehouse and which dbt version:

```
dbt run --select gannet
dbt test
```

To try it on the demo project (made-up data, DuckDB), clone
[gannet](https://github.com/gannetdata/gannet) beside this repository, build the program as
[its guidelines](https://github.com/gannetdata/gannet/blob/main/CONTRIBUTING.md#getting-started) say, and run this
from the `gannet` folder:

```
pip install dbt-core dbt-duckdb
cargo run --manifest-path demo/gannet_social/Cargo.toml -- --no-open --check
```
