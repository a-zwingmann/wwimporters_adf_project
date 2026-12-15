# Linked services

## Purpose

A linked service defines how ADF connects to a data store: where it is, how to authenticate and through which integration runtime. Datasets build on linked services and define the actual table or file.

## Linked services in this project

| Name | Type | Integration runtime | Authentication |
| --- | --- | --- | --- |
| `ls_sqlserver_wwimporters` | SQL Server (local) | `ir-selfhosted-local` | SQL login `adf_wwi_reader`, password from Key Vault |
| `ls_adls_wwimporters` | Azure Data Lake Storage Gen2 | `AutoResolveIntegrationRuntime` | System-assigned managed identity |
| `ls_keyvault_wwimporters` | Azure Key Vault | `AutoResolveIntegrationRuntime` | System-assigned managed identity |

## Naming

Pattern: `ls_<connection type>_<target>`, lowercase, words separated by underscores.

Underscores instead of hyphens: naming rules for objects inside ADF are stricter than for Azure resources, and underscores work everywhere.

## Best practices

- **No passwords in linked services.** Use managed identities for Azure resources and Key Vault references for everything else. Linked services are stored as JSON in the Git repository.
- **One linked service per data store**, reused by many datasets. Table or file details belong in datasets.
- **Always run Test connection** before building datasets on top of a linked service.
- **Grant the managed identity only the roles it needs**, on the resource itself:
  - Storage account: Storage Blob Data Contributor
  - Key Vault: Key Vault Secrets User

## Non-Azure sources (local SQL Server)

- **Integration runtime:** Select the self-hosted IR under "Connect via integration runtime". The Azure IR cannot reach a local machine.
- **No managed identity:** The local SQL Server does not know Microsoft Entra ID. Use a SQL login (or a Windows account with stored password).
- **SQL authentication must be enabled** on the instance (mixed mode).
- **Server name:** The IR runs on the same machine as SQL Server, so `localhost` addresses the default instance and keeps the machine name out of the repository. `MACHINE\NAME` addresses a named instance, not a Windows user.
- **Encryption:** The current SQL Server connector encrypts by default and validates the server certificate. A local SQL Server usually has a self-signed certificate, so set **Trust server certificate = Yes** (keep Encrypt = Mandatory). In production, install a certificate from a trusted authority instead.
- **TCP/IP:** Developer and Express editions may have TCP/IP disabled after installation. SSMS still connects locally via shared memory, so this is easy to miss.

## Key Vault references

1. Create the Key Vault with Azure RBAC as permission model.
2. Roles on the Key Vault: yourself **Key Vault Secrets Officer** (needed to create secrets, even as subscription owner), the ADF managed identity **Key Vault Secrets User**.
3. Create the secret. Secret names allow letters, digits and hyphens only, no underscores (here: `sql-adf-wwi-reader-password`).
4. Create the Key Vault linked service **first**. The "AKV linked service" dropdown in other linked services lists Key Vault linked services, not Key Vaults.
5. In the SQL Server linked service switch the password from "Password" to "Azure Key Vault" and select linked service and secret.

## Pitfalls

| Error | Cause | Fix |
| --- | --- | --- |
| Error 26, "Error Locating Server/Instance Specified" | Server name contains an instance name that does not exist | Use `localhost` or the machine name without instance for the default instance |
| "A network-related or instance-specific error" | TCP/IP disabled or SQL Server service not running | Enable TCP/IP in SQL Server Configuration Manager, restart the service |
| "The certificate chain was issued by an authority that is not trusted" | Self-signed certificate on the local SQL Server | Trust server certificate = Yes |
| "Login failed for user" | Wrong password, secret not readable or SQL authentication disabled | Check secret, Key Vault role, mixed mode |
| AKV linked service dropdown empty | No Key Vault linked service exists yet | Create it first |
| Key Vault not listed when creating the Key Vault linked service | List depends on your own access and the selected subscription | Choose "Enter manually" and use the vault URI |
| Secret list empty or access denied | Role for the managed identity missing or not yet effective | Assign Key Vault Secrets User, wait a few minutes |

## Source-specific note: WideWorldImporters

WideWorldImporters ships with row level security on `Sales.Customers`. While it is active, a login with only `db_datareader` may see no or only some customers. Test what `adf_wwi_reader` actually sees before relying on full loads.
