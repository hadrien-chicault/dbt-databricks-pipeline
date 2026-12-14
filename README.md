# dbt Databricks Pipeline

<p align="center">
  <strong>A Python and dbt project for building analytics pipelines on Databricks.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Python-3.14%2B-3776AB?logo=python&logoColor=white" alt="Python 3.14+"/>
  <img src="https://img.shields.io/badge/dbt-2.0%2B-FF694B?logo=dbt&logoColor=white" alt="dbt"/>
  <img src="https://img.shields.io/badge/Databricks-Lakehouse-FF3621?logo=databricks&logoColor=white" alt="Databricks"/>
  <img src="https://img.shields.io/badge/Package%20Manager-uv-DE5FE9" alt="uv"/>
</p>

---

## Overview

**dbt Databricks Pipeline** is a project combining Python and dbt to structure and manage analytical data transformations on Databricks.

The repository contains two main components:

- **Python package:** A Python application managed with `uv`, providing the foundation for pipeline-related tooling.
- **Analytics project:** A dbt project designed to organize SQL transformations into distinct modeling layers.

The dbt project follows a layered approach, separating staging, intermediate transformations and analytical marts.

## Architecture

The analytics project is organized into three logical transformation layers:

```mermaid
flowchart TD
    A["Databricks Data Sources"] --> B["Staging Layer"]
    B --> C["Intermediate Layer"]
    C --> D["Marts Layer"]

    B --> E["Cleaned and Standardized Data"]
    C --> F["Business Transformations"]
    D --> G["Analytics-Ready Tables"]
```

### Data modeling layers

| Layer | Materialization | Schema configuration | Purpose |
|---|---|---|---|
| Staging | View | staging | Standardize and prepare source data |
| Intermediate | View | intermediate | Organize reusable business transformations |
| Marts | Table | marts | Provide analytics-ready datasets |
| Seeds | Table (dbt default) | seeds | Load static CSV datasets |

The dbt configuration also enables persistence of model and column documentation in Databricks.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python 3.14+ | Application runtime |
| dbt | SQL transformation framework |
| Databricks | Lakehouse and data processing platform |
| uv | Python dependency and project management |
| SQL / Jinja | Data transformation and dbt templating |

## Repository Structure

```text
dbt-databricks-pipeline/
│
├── analytics/
│   ├── dbt_project.yml
│   ├── models/
│   │   ├── staging/
│   │   ├── intermediate/
│   │   └── marts/
│   └── ...
│
├── src/
│   └── dbt_databricks_pipeline/
│       └── __init__.py
│
├── .gitignore
├── .python-version
├── pyproject.toml
├── uv.lock
└── README.md
```

## Prerequisites

Before getting started, make sure you have:

- Python 3.14 or later.
- [uv](https://docs.astral.sh/uv/) installed.
- Access to a Databricks workspace.
- A Databricks SQL Warehouse or compatible compute resource.
- A dbt Databricks adapter compatible with the installed dbt version.
- Valid Databricks credentials.

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/hadrien-chicault/dbt-databricks-pipeline.git

cd dbt-databricks-pipeline
```

### 2. Install dependencies

Synchronize the project environment using uv:

```bash
uv sync
```

This installs the dependencies declared in `pyproject.toml` and uses `uv.lock` to keep the environment reproducible.

Install dbt project dependencies:

```bash
uv run dbt deps --project-dir analytics
```

**Important:** Verify that the Databricks adapter is installed and compatible with the selected dbt engine. The current lockfile does not list `dbt-databricks` as a dependency.

### 3. Configure Databricks connectivity

The dbt project uses the `databricks` profile, as defined in `analytics/dbt_project.yml`.

Create a dbt profile in:

```text
~/.dbt/profiles.yml
```

Configure the connection according to your Databricks environment.

The required connection information typically includes:

- Workspace hostname.
- SQL Warehouse HTTP path.
- Authentication credentials.
- Target catalog and schema.

Example profile structure (adapt the values to your Databricks workspace):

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

Set the required environment variables:

```bash
export DATABRICKS_HOST="your-workspace-host"
export DATABRICKS_HTTP_PATH="your-sql-warehouse-http-path"
export DATABRICKS_TOKEN="your-access-token"
```

**Security:** Never commit access tokens, passwords or other sensitive credentials to the repository. Prefer environment variables or a dedicated secrets manager.

### 4. Validate the dbt configuration

Once the adapter and Databricks profile are configured, validate the connection:

```bash
uv run dbt debug --project-dir analytics
```

### 5. Run the dbt pipeline

Install dbt project dependencies:

```bash
uv run dbt deps --project-dir analytics
```

Execute the transformations and tests:

```bash
uv run dbt build --project-dir analytics
```

Additional useful commands:

```bash
# Execute models
uv run dbt run --project-dir analytics

# Run data quality tests
uv run dbt test --project-dir analytics

# Compile SQL without executing models
uv run dbt compile --project-dir analytics

# Generate project documentation
uv run dbt docs generate --project-dir analytics
```

### 6. Inspect model results

Display the results of a specific model:

```bash
uv run dbt show --project-dir analytics --select in_demand_skills
```

Limit the number of returned rows:

```bash
uv run dbt show --project-dir analytics \
  --select in_demand_skills --limit 100
```

## dbt Configuration

The dbt project configuration is located in:

```text
analytics/dbt_project.yml
```

Current configuration:

```yaml
name: analytics

profile: databricks

clean-targets:
  - "target"
  - "dbt_packages"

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

### Schema organization

The project uses different schema configurations for each modeling layer.

The final physical schema names depend on the target schema and dbt's schema generation logic.

For example, with a development target schema named `dev`, the default naming convention can generate:

| Layer | Target schema | Generated schema |
|---|---|---|
| Staging | dev | dev_staging |
| Intermediate | dev | dev_intermediate |
| Marts | dev | dev_marts |
| Seeds | dev | dev_seeds |

This allows the different transformation layers to remain logically separated.

## Data Quality and Testing

Data quality is an important part of the analytics pipeline.

dbt provides built-in data tests to validate model constraints and relationships.

### Primary Keys (PK)

A primary key should contain unique and non-null values.

Example:

```yaml
models:
  - name: customers
    columns:
      - name: customer_id
        data_tests:
          - unique
          - not_null
```

### Foreign Keys (FK)

A foreign key should reference an existing record in the parent model.

Example:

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

### Available data tests

| Test | Description |
|---|---|
| `unique` | Checks that values are unique |
| `not_null` | Checks that values are not null |
| `relationships` | Checks referential integrity |
| `accepted_values` | Checks allowed values |

**Note:** These examples illustrate how to configure tests. They do not imply that these tests are already implemented across the repository.

dbt tests validate data integrity when executed. They do not automatically enforce physical SQL constraints on every INSERT or UPDATE.

Run the tests with:

```bash
uv run dbt test --project-dir analytics
```

Or build the models and execute their associated tests:

```bash
uv run dbt build --project-dir analytics
```

## Python Application

The repository also exposes a Python command-line entry point:

```bash
uv run dbt-databricks-pipeline
```

The current entry point is a minimal placeholder intended as a starting point for future Python functionality.

## Development

### Install development dependencies

```bash
uv sync
```

### Run the Python application

```bash
uv run dbt-databricks-pipeline
```

### Update dependencies

```bash
uv lock --upgrade
```

### Clean local dbt artifacts

```bash
uv run dbt clean --project-dir analytics
```

This command removes configured local build directories such as `target/` and `dbt_packages/`. It does not delete database tables, views or schemas.

## Development Workflow

Recommended workflow:

1. Develop or update staging models.
2. Implement reusable business transformations in intermediate models.
3. Build analytical marts.
4. Add model and column documentation.
5. Define primary key and foreign key tests.
6. Validate SQL transformations.
7. Execute dbt tests.
8. Build and review the pipeline.

Useful commands:

```bash
# Validate connection
uv run dbt debug --project-dir analytics

# Compile SQL
uv run dbt compile --project-dir analytics

# Execute a specific model
uv run dbt run --project-dir analytics --select in_demand_skills

# Inspect model results
uv run dbt show --project-dir analytics --select in_demand_skills

# Execute tests
uv run dbt test --project-dir analytics

# Build models and tests
uv run dbt build --project-dir analytics
```

## Roadmap

Potential areas for future development include:

- [ ] Implement the Python pipeline entry point.
- [ ] Finalize Databricks authentication configuration.
- [ ] Implement and expand staging SQL models.
- [ ] Develop reusable intermediate transformations.
- [ ] Build analytical marts.
- [ ] Add primary key and foreign key data tests.
- [ ] Add source definitions and freshness checks.
- [ ] Add automated CI/CD workflows.
- [ ] Integrate pipeline orchestration and monitoring.
- [ ] Generate and publish dbt documentation.

## Useful Resources

- [dbt Documentation](https://docs.getdbt.com/)
- [Databricks Documentation](https://docs.databricks.com/)
- [Databricks dbt Integration](https://docs.databricks.com/aws/en/partners/prep/dbt)
- [uv Documentation](https://docs.astral.sh/uv/)
- [dbt Databricks Adapter](https://github.com/databricks/dbt-databricks)

## License

No license has currently been specified for this repository.
