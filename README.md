# dbt Databricks Pipeline

<p align="center">
  **A modern analytics engineering project built with Python, dbt and Databricks.**
</p>

<p align="center">
  ![Python](https://img.shields.io/badge/Python-3.14%2B-3776AB?logo=python&logoColor=white)
  ![dbt](https://img.shields.io/badge/dbt-2.0%2B-FF694B?logo=dbt)
  ![Databricks](https://img.shields.io/badge/Databricks-Lakehouse-FF3621?logo=databricks)
  ![uv](https://img.shields.io/badge/uv-Package%20Manager-DE5FE9)
</p>

---

## 1. Project Overview

This project implements an analytics engineering pipeline using **dbt Core and Databricks**.

It aims to transform raw datasets into structured, documented and analytics-ready data models.

The project follows a modular architecture based on three transformation layers:

- **Staging:** source extraction, cleaning and standardization.
- **Intermediate:** business logic and reusable transformations.
- **Marts:** final analytical datasets designed for reporting and analysis.

Python and `uv` are used to manage the project environment and dependencies.

## 2. Architecture

```mermaid
flowchart TD
    A["Databricks Sources"] --> B["Staging"]
    B --> C["Intermediate"]
    C --> D["Marts"]

    B --> E["Cleaned Data"]
    C --> F["Business Logic"]
    D --> G["Analytics-Ready Data"]

    G --> H["BI / Reporting"]
```

### Data modeling layers

| Layer | Materialization | Responsibility |
|---|---|---|
| Staging | View | Clean and standardize source data |
| Intermediate | View | Apply reusable business transformations |
| Marts | Table | Deliver business-oriented datasets |

Model documentation is persisted in Databricks using dbt's `persist_docs` configuration.

## 3. Technology Stack

| Technology | Purpose |
|---|---|
| Python 3.14+ | Application runtime |
| dbt | SQL transformations and testing |
| Databricks | Lakehouse platform |
| uv | Python dependency management |
| SQL / Jinja | Data transformations |
| YAML | Configuration and data quality tests |

## 4. Repository Structure

```text
dbt-databricks-pipeline/
│
├── analytics/
│   ├── dbt_project.yml
│   ├── models/
│   │   ├── staging/
│   │   ├── intermediate/
│   │   └── marts/
│   ├── tests/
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

## 5. Getting Started

### Prerequisites

- Python 3.14+
- [uv](https://docs.astral.sh/uv/)
- Databricks workspace
- Databricks SQL Warehouse
- dbt Databricks adapter
- Databricks authentication credentials

### Clone the repository

```bash
git clone https://github.com/hadrien-chicault/dbt-databricks-pipeline.git

cd dbt-databricks-pipeline
```

### Install dependencies

```bash
uv sync
```

Install dbt project dependencies:

```bash
uv run dbt deps --project-dir analytics
```

### Configure Databricks connection

Create the following file:

```text
~/.dbt/profiles.yml
```

Example configuration:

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

**Security:** Never commit credentials or access tokens to Git.

Make sure the `dbt-databricks` adapter is installed and compatible with your dbt installation.

### Validate the connection

```bash
uv run dbt debug --project-dir analytics
```

## 6. Running the Pipeline

### Build all models and execute tests

```bash
uv run dbt build --project-dir analytics
```

### Run models only

```bash
uv run dbt run --project-dir analytics
```

### Execute data quality tests

```bash
uv run dbt test --project-dir analytics
```

### Display model results

```bash
uv run dbt show --project-dir analytics --select in_demand_skills
```

Display up to 100 rows:

```bash
uv run dbt show --project-dir analytics \
  --select in_demand_skills --limit 100
```

### Generate dbt documentation

```bash
uv run dbt docs generate --project-dir analytics
```

## 7. Data Quality and Referential Integrity

Data quality is an essential part of the pipeline.

dbt provides built-in tests to validate primary key and foreign key relationships.

### Primary Key (PK)

A primary key must be unique and not null.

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

### Foreign Key (FK)

A foreign key must reference an existing record in the parent model.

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

**Important:** dbt tests validate data integrity when executed. They do not automatically enforce physical SQL constraints on every INSERT or UPDATE.

Run the tests with:

```bash
uv run dbt build --project-dir analytics
```

## 8. Development Environments

The project uses separate development and production targets to isolate transformations.

Example:

| Environment | Schema | Purpose |
|---|---|---|
| DEV | dev | Development and experimentation |
| PROD | prod | Production analytics |

The active target is configured in `profiles.yml`.

To execute against a specific target:

```bash
uv run dbt build --project-dir analytics --target dev
```

```bash
uv run dbt build --project-dir analytics --target prod
```

**Warning:** Always verify the active target before executing destructive operations.

To remove generated local dbt artifacts:

```bash
uv run dbt clean --project-dir analytics
```

This does not delete database tables or schemas.

## 9. Development Workflow

Recommended workflow:

1. Create or update a staging model.
2. Implement business transformations in intermediate models.
3. Create analytical marts.
4. Add schema documentation and data quality tests.
5. Validate transformations locally.
6. Build and test the pipeline.
7. Review changes before merging.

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

## 10. Python Application

The repository also provides a Python CLI entry point:

```bash
uv run dbt-databricks-pipeline
```

The current implementation is a minimal starting point for future pipeline automation.

## 11. Roadmap

- [x] Set up Python project with uv.
- [x] Initialize dbt project.
- [x] Configure staging, intermediate and marts layers.
- [x] Enable model and column documentation persistence.
- [ ] Implement source definitions and freshness checks.
- [ ] Develop reusable SQL transformations.
- [ ] Add primary key and foreign key data tests.
- [ ] Implement development and production workflows.
- [ ] Add automated CI/CD with GitHub Actions.
- [ ] Integrate pipeline orchestration.
- [ ] Improve logging and