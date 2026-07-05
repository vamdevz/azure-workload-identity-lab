# Sentinel Setup

Terraform enables Sentinel on the Log Analytics workspace when `enable_sentinel = true`.

## Post-deploy steps (portal)

1. **Microsoft Sentinel** → your workspace → **Connect**
2. Enable data connectors:
   - **Azure Active Directory** → Managed Identity sign-in logs
   - **Azure Activity**
   - **Key Vault** (if not already via diagnostic settings)
3. Install **Continuous Threat Monitoring for GitHub** from Content Hub (optional — for P4 correlation)

## Validate log ingestion

```kusto
// Managed identity sign-ins
AADManagedIdentitySignInLogs
| where TimeGenerated > ago(1h)
| summarize count() by ServicePrincipalName

// Key Vault audit
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.KEYVAULT"
| where Category == "AuditEvent"
| summarize count() by OperationName

// Storage reads
StorageBlobLogs
| where TimeGenerated > ago(1h)
| summarize count() by OperationName
```

## Import KQL rules

Copy queries from `kql/` into Sentinel **Analytics** → **Scheduled query rules**.

| File | Purpose |
|------|---------|
| `sentinel-bulk-keyvault-access.kql` | P1 — bulk secret reads |
| `sentinel-storage-exfil-phidata.kql` | P2 — large downloads (edit account name) |
| `sentinel-federated-cred-changed.kql` | P3 — federated cred CRUD |
| `sentinel-github-pr-prod-mi-signin.kql` | P4 — GitHub + MI correlation |

Update resource names in queries after deploy:

```bash
terraform -chdir=terraform output
```
