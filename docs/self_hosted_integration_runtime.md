# Self-hosted integration runtime

## Purpose

The self-hosted integration runtime (IR) is a Windows service that runs on a local machine and executes Azure Data Factory activities against data sources Azure cannot reach directly. In this project it connects ADF to the local SQL Server with WideWorldImporters.

| Item | Value |
| --- | --- |
| IR name in ADF | `ir-selfhosted-local` |
| Node (machine) | `<ir-host>`, the local machine that also runs SQL Server |
| Used by | `ls_sqlserver_wwimporters` |

## How it works

- **Outbound only:** The IR connects to Azure over HTTPS (port 443) and polls for work. No inbound ports, no router configuration.
- **Data moves directly:** For a copy from the local SQL Server to the data lake, the IR reads from the source and writes to the sink itself. Data does not pass through the ADF service. The machine therefore needs network access to the sink (storage account).
- **Files are created on the IR machine:** Formats like Parquet are written by the IR, which is why the IR machine needs the matching runtime (see pitfalls).
- **Two IRs in this project:** The self-hosted IR for the local SQL Server, the Azure IR (`AutoResolveIntegrationRuntime`) for everything reachable from Azure (data lake, Key Vault, Azure SQL, public APIs).

## Setup

1. ADF Studio: Manage → Integration runtimes → New → Azure, Self-Hosted → Self-Hosted → name → Create.
2. Use **Manual setup**: download and install Microsoft Integration Runtime, then register the node with Key1 from the IR in ADF.
3. Check: status **Running** in ADF and "connected to the cloud service" in the local Microsoft Integration Runtime app.

Registering an already installed IR from the command line (run as administrator):

```
"C:\Program Files\Microsoft Integration Runtime\5.0\Shared\dmgcmd.exe" -RegisterNewNode "<Key1>"
```

## Best practices

- **Create the IR in ADF first, then install and register.** The installation alone connects nothing; only the authentication key links a machine to a specific IR.
- **Prefer manual setup over express setup.** Every step is visible, so a failed step is obvious.
- **Two keys exist for rotation.** Both work the same; regenerate one while the other is in use.
- **Use a SQL login with minimal rights** for the source connection (`db_datareader` here), not an admin login.
- **Keep secrets out of ADF** by storing passwords in Key Vault (see linked services documentation).
- **Leave auto-update enabled** unless there is a reason to control update timing.

## Pitfalls

| Symptom | Cause | Fix |
| --- | --- | --- |
| IR status **Unavailable** right after creation | No node registered yet | Register the machine with Key1 |
| Express setup finished, but no IR app on the machine and no IR in ADF | Express setup did not complete | Use manual setup |
| App not found under "Configuration Manager" in the start menu | The app is named **Microsoft Integration Runtime** | Search for that name |
| Pipeline runs fail at night or on weekends | Machine off, asleep or hibernating | Schedule triggers when the machine is on; disable sleep during run windows |
| Parquet sink fails on the self-hosted IR | Parquet is written on the IR machine and needs 64-bit Java | Install a 64-bit JRE or OpenJDK, or use CSV |
| Copy to storage fails although the linked service test works from Azure | IR machine cannot reach the storage account | Check the storage account network settings and the machine's internet access |

## Notes for this project

- Credentials entered for linked services that run on this IR can be stored encrypted on the machine ("credential store: local"). With Key Vault references nothing has to be stored there.
- The IR runs as the service account `NT SERVICE\DIAHostService`. This does not matter for SQL authentication, because the SQL login from the linked service is used.
