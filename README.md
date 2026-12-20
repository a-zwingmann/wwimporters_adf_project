# wwimporters_adf_project

Learning project for Azure Data Factory: a metadata-driven pipeline that loads data from an on-premises SQL Server into Azure, with full and incremental loads controlled by a control table.

The goal is to learn Azure Data Factory by building something that works like a production setup, not by following a course.

## What it does today

- Loads tables from the WideWorldImporters sample database on a local SQL Server into Azure Data Lake Storage via a self-hosted integration runtime
- Decides **what** to load and **how** from a control table in Azure SQL Database: adding a table means adding a row, not building a pipeline
- Loads small tables completely and large tables incrementally using watermarks
- Generates new and changed orders daily on the source, so incremental loads always have real deltas

## Architecture

| Component | Purpose |
| --- | --- |
| SQL Server 2025 (local) | Source system with WideWorldImporters; a SQL Agent job generates new and changed orders daily |
| Self-hosted integration runtime | Connects Azure Data Factory to the local SQL Server, outbound only |
| Azure Data Factory | Orchestration and data movement, connected to this repository via Git integration |
| Azure Data Lake Storage Gen2 | Containers `raw` |
| Azure SQL Database | Schemas `control` (control table, watermarks), `stage` (current load only, truncated before each copy) and `target` (full dataset, loaded by stored procedures, daily order value in EUR) |
| Azure Key Vault | Password of the source SQL login |

Authentication: managed identity for all Azure resources. The only password (SQL login on the local server) is stored in Key Vault, so no secrets are stored in Data Factory or in this repository.

## Pipelines

| Pipeline | Purpose |
| --- | --- |
| `pl_load_all_tables` | Reads active tables from the control table and runs `pl_copy_table` for each (Lookup, ForEach, batch count 3) |
| `pl_copy_table` | Copies one table from the local SQL Server to `raw` as CSV; branches into full or incremental load depending on the control table, then runs `pl_stage_and_load` |
| `pl_copy_ecb_exchange_rates` | Loads daily USD/EUR reference rates from the ECB API to `raw` as CSV (sliding window of 7 days, or from a given start date), then runs `pl_stage_and_load` |
| `pl_stage_and_load` | Copies one CSV file from `raw` into its stage table in Azure SQL and runs the table's load procedure into `target` |

Incremental loads determine the new upper watermark before copying and update the watermark only after a successful copy. Details: [docs/incremental_loads.md](docs/incremental_loads.md).

## Repository structure

| Folder | Content |
| --- | --- |
| `adf/` | Azure Data Factory objects, managed by the ADF Git integration |
| `sql/` | SQL scripts: control table, stored procedures, logins and users, source data simulation |
| `docs/` | Documentation: setup, design decisions, pitfalls |

## Documentation

- [Self-hosted integration runtime](docs/self_hosted_integration_runtime.md)
- [Linked services](docs/linked_services.md)
- [Incremental loads with watermarks](docs/incremental_loads.md)
- [Parameters and variables](docs/parameters_variables.md)

## Status and roadmap

| Phase | Content | Status |
| --- | --- | --- |
| 1 | First copy via self-hosted integration runtime | Done |
| 2 | Parameterised datasets and pipelines | Done |
| 3 | Control table, Lookup and ForEach | Done |
| 4 | Incremental loads with watermarks | Done |
| 5 | ECB exchange rates via REST API | Done |
| 6 | Load `raw` into stage tables in Azure SQL, MERGE into target, convert amounts to EUR | Done |
| 7 | Master pipeline, triggers, run log, error paths, alerts | Planned |
| 8 | Second factory, automated deployment from GitHub | Planned |
| Optional | Change Data Capture instead of watermarks, to detect deletes | Planned |