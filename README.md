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

    style A fill:#FF3621,color:#fff
    style B fill:#3776AB,color:#fff
    style C fill:#3776AB,color:#fff
    style D fill:#2E8B57,color:#fff
```

### Data modeling layers

| Layer | Materialization | Purpose |
|---|---|---|
| Staging | View | Standardize and prepare source data. |
| Intermediate | View | Organize reusable business transformations. |
| Marts | Table | Provide analytics-ready datasets. |

The dbt configuration also enables persistence of model and column documentation in Databricks.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python 3.14+ | Application runtime |
| dbt 2.0+ | SQL transformation framework |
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
│   │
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
- A compatible dbt Databricks adapter.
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

**Security:** Never commit access tokens, passwords or other sensitive credentials to the repository. Prefer environment variables or a dedicated secrets manager.

Make sure the Databricks adapter compatible with your installed dbt version is available in the execution environment.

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

# Generate project documentation
uv run dbt docs generate --project-dir analytics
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

## Configuration

The dbt project configuration is located in:

```text
analytics/dbt_project.yml
```

Current configuration highlights:

- Project name: `analytics`.
- Databricks profile: `databricks`.
- Staging models are materialized as views.
- Intermediate models are materialized as views.
- Marts models are materialized as tables.
- Model and column documentation persistence is enabled.

## Roadmap

Potential areas for future development include:

- [ ] Implement the Python pipeline entry point.
- [ ] Configure and document Databricks authentication.
- [ ] Implement staging SQL models.
- [ ] Develop reusable intermediate transformations.
- [ ] Build analytical marts.
- [ ] Add dbt data quality tests.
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

