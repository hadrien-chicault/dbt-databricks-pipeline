# dbt Databricks Pipeline

A version-controlled analytics engineering project built with **dbt**, **Databricks**, and **Python**. The project structures SQL transformations into reusable modeling layers and uses **Databricks Workflows** to orchestrate pipeline execution.

[![dbt](https://img.shields.io/badge/dbt-transformations-orange)](https://www.getdbt.com/)
[![Databricks](https://img.shields.io/badge/Platform-Databricks-red)](https://www.databricks.com/)
[![Python](https://img.shields.io/badge/Python-3.14%2B-blue)](https://www.python.org/)
[![uv](https://img.shields.io/badge/dependencies-uv-purple)](https://docs.astral.sh/uv/)

---

## Project overview

This repository contains the code and configuration for an analytics pipeline running on Databricks.

It brings together:

- **dbt** for SQL-based data transformations, modular models, documentation, and data tests.
- **Databricks** as the lakehouse platform on which the transformations run.
- **Databricks Workflows** to orchestrate pipeline execution.
- **Python and uv** for the project environment and dependency management.
- **GitHub** for source control and versioning.

The dbt project is organized into three main modeling layers: `staging`, `intermediate`, and `marts`. This separation makes transformations easier to understand, maintain, test, and extend.

## Architecture

The high-level flow is:

```mermaid
flowchart TD
    A["Source data available in Databricks"] --> B["Databricks Workflows"]
    B --> C["dbt execution"]
    C --> D["Staging"]
    D --> E["Intermediate"]
    E --> F["Marts"]
    F --> G["Analytics-ready datasets"]

    H["GitHub repository"] -. "Versioned dbt code" .-> C
    C --> I["dbt tests and documentation"]
```

Databricks Workflows orchestrates the execution of the dbt pipeline. dbt manages the dependencies between models and applies the transformations in the appropriate order.

### dbt modeling layers

| Layer | Materialization | Schema | Purpose |
|---|---|---|---|
| Staging | View | `staging` | Clean, standardize, and prepare source data. |
| Intermediate | View | `intermediate` | Build reusable business transformations. |
| Marts | Table | `marts` | Publish datasets designed for analytics and downstream consumption. |
| Seeds | Table (dbt default) | `seeds` | Load static CSV datasets into the project. |

The project is configured to persist model and column descriptions in Databricks (`persist_docs`).

> **Note:** The final physical schema names depend on the selected dbt target schema and dbt's schema-generation behavior. For example, a target schema named `dev` may produce `dev_staging`, `dev_intermediate`, `dev_marts`, and `dev_seeds`.

## Orchestration with Databricks

The pipeline is orchestrated from the Databricks workspace using **Databricks Workflows**.

This separates responsibilities:

- **GitHub** stores and versions the project code.
- **Databricks Repos / Git folders** make the repository available in the workspace.
- **dbt** defines the transformation logic and model dependencies.
- **Databricks Workflows** coordinates pipeline execution.

The workflow can be used to run the dbt project as part of a repeatable process. The exact job tasks, schedule, compute configuration, and alerting depend on the Databricks workspace configuration.

## Repository structure

```text
dbt-databricks-pipeline/
│
├── analytics/
│   ├── dbt_project.yml
│   ├── models/
│   │   ├── staging/
│   │   ├── intermediate/
│   │   └── marts/
│   ├── seeds/
│   └── ...
│
├── scripts/
│   └── ...
│
├── src/
│   └── dbt_databricks_pipeline/
│       └── ...
│
├── .gitignore
├── .python-version
├── pyproject.toml
├── uv.lock
└── README.md
```

| Path | Description |
|---|---|
| `analytics/` | dbt project: project configuration, models, seeds, and related resources. |
| `analytics/models/staging/` | Source-oriented preparation and standardization models. |
| `analytics/models/intermediate/` | Reusable transformation logic. |
| `analytics/models/marts/` | Final analytical models. |
| `scripts/` | Project scripts and supporting utilities. |
| `src/dbt_databricks_pipeline/` | Python package source code. |
| `pyproject.toml` | Python project metadata and dependencies. |
| `uv.lock` | Locked Python dependency versions. |

## Technology stack

| Technology | Role |
|---|---|
| [Databricks](https://docs.databricks.com/) | Lakehouse platform and execution environment. |
| [Databricks Workflows](https://docs.databricks.com/aws/en/jobs/) | Pipeline orchestration. |
| [dbt](https://docs.getdbt.com/) | SQL transformation framework and data testing. |
| [dbt-databricks](https://docs.getdbt.com/docs/core/connect-data-platform/databricks-setup) | dbt adapter for Databricks connectivity. |
| [Python](https://www.python.org/) | Project runtime and supporting code. |
| [uv](https://docs.astral.sh/uv/) | Python dependency and environment management. |
| SQL / Jinja | Data transformations and dbt templating. |
| Git / GitHub | Source control and collaboration. |

## Getting started

### Prerequisites

Before running the project locally, make sure you have:

- Python **3.14 or later**.
- [`uv`](https://docs.astral.sh/uv/) installed.
- Access to a Databricks workspace.
- A Databricks SQL Warehouse or another compute resource supported by your dbt setup.
- A compatible dbt installation and the `dbt-databricks` adapter.
- Databricks connection credentials and the required permissions.

### 1. Clone the repository

```bash
git clone https://github.com/hadrien-chicault/dbt-databricks-pipeline.git
cd dbt-databricks-pipeline
```

### 2. Set up the Python environment

```bash
uv sync
```

This installs the dependencies declared in `pyproject.toml` and uses `uv.lock` to keep the environment reproducible.

Make sure the `dbt-databricks` adapter is available in the environment and compatible with the dbt version you use. The project dependency list should be checked and updated if the adapter is not installed through your current environment setup.

### 3. Configure Databricks connectivity

The dbt project uses the `databricks` profile.

Create or update the dbt profile file:

```text
~/.dbt/profiles.yml
```

Example profile (adapt it to your workspace and authentication method):

```yaml
databricks:
  target: dev
  outputs:
    dev:
      type: databricks
      catalog: main
      schema: dev
      host: "{{ env_var('DATABRICKS_HOST') }}"
      http_path: "{{ env_var('DATABRICKS_HTTP_PATH') }}"
      token: "{{ env_var('DATABRICKS_TOKEN') }}"
      threads: 4
```

Set the corresponding environment variables:

```bash
export DATABRICKS_HOST="your-workspace-host"
export DATABRICKS_HTTP_PATH="your-sql-warehouse-http-path"
export DATABRICKS_TOKEN="your-access-token"
```

**Security:** Never commit tokens, passwords, or other credentials to Git. Use environment variables or a secrets manager.

### 4. Install dbt package dependencies

```bash
uv run dbt deps --project-dir analytics
```

### 5. Check the connection

```bash
uv run dbt debug --project-dir analytics
```

### 6. Build the pipeline

```bash
uv run dbt build --project-dir analytics
```

`dbt build` builds selected resources in dependency order and runs applicable tests.

## Useful dbt commands

Run these commands from the repository root:

| Command | Description |
|---|---|
| `uv run dbt debug --project-dir analytics` | Check the dbt configuration and connection. |
| `uv run dbt deps --project-dir analytics` | Install dbt package dependencies. |
| `uv run dbt compile --project-dir analytics` | Compile the project without executing models. |
| `uv run dbt run --project-dir analytics` | Execute models. |
| `uv run dbt test --project-dir analytics` | Run configured data tests. |
| `uv run dbt build --project-dir analytics` | Build selected resources and run applicable tests. |
| `uv run dbt docs generate --project-dir analytics` | Generate dbt documentation artifacts. |
| `uv run dbt clean --project-dir analytics` | Remove configured local dbt build directories. |

To run or inspect a specific model:

```bash
uv run dbt run --project-dir analytics --select in_demand_skills

uv run dbt show --project-dir analytics --select in_demand_skills --limit 100
```

Replace `in_demand_skills` with the name of a model available in the project.

## dbt configuration

The main dbt configuration is located in:

```text
analytics/dbt_project.yml
```

The project configures the modeling layers as follows:

```yaml
models:
  analytics:
    +persist_docs:
      relation: true
      columns: true

    staging:
      +materialized: view
      +schema: staging

    intermediate:
      +materialized: view
      +schema: intermediate

    marts:
      +materialized: table
      +schema: marts

seeds:
  analytics:
    +schema: seeds
    +persist_docs:
      relation: true
      columns: true
```

This configuration keeps the transformation layers logically separated and persists model and column documentation in the target platform.

## Data quality and testing

dbt supports data tests that help validate the quality and consistency of analytical models.

Common examples include:

| Test | Purpose |
|---|---|
| `unique` | Checks that values are unique. |
| `not_null` | Checks that values are not null. |
| `relationships` | Checks referential integrity between models. |
| `accepted_values` | Checks that values belong to an expected set. |

Example YAML configuration:

```yaml
models:
  - name: customers
    columns:
      - name: customer_id
        data_tests:
          - unique
          - not_null
```

Example relationship test:

```yaml
models:
  - name: orders
    columns:
      - name: customer_id
        data_tests:
          - not_null
          - relationships:
              arguments:
                to: ref('customers')
                field: customer_id
```

Run the configured tests with:

```bash
uv run dbt test --project-dir analytics
```

Or build models and run their associated tests:

```bash
uv run dbt build --project-dir analytics
```

These examples illustrate available dbt test configurations; they should not be interpreted as confirmation that every test is already implemented across the project.

## Documentation

The project enables persistence of model and column descriptions in Databricks through `persist_docs`.

Generate dbt documentation artifacts with:

```bash
uv run dbt docs generate --project-dir analytics
```

For useful documentation, add descriptions to models and columns in the relevant YAML files.

## Development workflow

A typical development cycle is:

1. Update or create staging models.
2. Add reusable transformations in the intermediate layer.
3. Build or update analytical marts.
4. Document models and columns.
5. Add relevant data tests.
6. Validate the dbt configuration and SQL compilation.
7. Run the tests and build the project.
8. Commit and push the changes to GitHub.
9. Pull the updated repository into the Databricks workspace when needed.
10. Execute and monitor the pipeline through Databricks Workflows.

## Python package

The repository also defines a Python command-line entry point:

```bash
uv run dbt-databricks-pipeline
```

The current entry point is a minimal starting point for future Python functionality. The main analytics transformations are defined in the dbt project under `analytics/`.

## Roadmap

Potential next steps for the project include:

- Extend staging, intermediate, and marts models.
- Expand data quality tests and source definitions.
- Add source freshness checks where relevant.
- Improve model and column documentation.
- Enhance pipeline monitoring and failure notifications.
- Add automated CI/CD checks.

## Useful resources

- [dbt documentation](https://docs.getdbt.com/)
- [dbt with Databricks](https://docs.getdbt.com/docs/core/connect-data-platform/databricks-setup)
- [Databricks documentation](https://docs.databricks.com/)
- [Databricks Workflows documentation](https://docs.databricks.com/aws/en/jobs/)
- [uv documentation](https://docs.astral.sh/uv/)

## License

No license is currently specified in this repository.
