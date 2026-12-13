# wwimporters_adf_project

Learning project for Azure Data Factory: a metadata-driven pipeline that loads data from an on-premises SQL Server and a public REST API into Azure.

## Goal

- Load sales data from the WideWorldImporters sample database (local SQL Server) into Azure via a self-hosted integration runtime
- Drive all loads from a control table instead of one pipeline per table
- Load incrementally using watermarks, later Change Data Capture
- Add daily ECB exchange rates and convert sales amounts from USD to EUR
- Orchestrate, monitor and deploy everything as you would in production

## Architecture

| Component | Purpose |
| --- | --- |
| SQL Server 2025 (local) | Source system with WideWorldImporters; a SQL Agent job generates new orders daily |
| Self-hosted integration runtime | Connects Azure Data Factory to the local SQL Server |
| ECB Data Portal API | Source for daily exchange rates |
| Azure Data Factory | Orchestration and data movement |
| Azure Data Lake Storage Gen2 | Containers `raw`, `stage`, `target` |
| Azure SQL Database | Control table, run log, stage and target tables |

## Repository structure

| Folder | Content |
| --- | --- |
| `adf/` | Azure Data Factory objects (managed by the ADF Git integration) |
| `sql/` | SQL scripts: control table, stored procedures, logins |

## Status

Work in progress.