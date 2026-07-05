# Incident Simulation (Part 3 Practice)

Simulates the Teladoc scenario: prod runtime MI abused via `pull_request` federated credential.

## Enable misconfiguration (lab only)

```bash
./scripts/simulate-incident.sh
```

This sets `simulate_misconfig = true` and creates:

```
subject: repo:<org>/azure-workload-identity-lab:pull_request
```

on the **runtime** MI (which has Key Vault + Storage access).

## Attack path to practice

1. Open a PR on your repo
2. Temporarily add a workflow step using **runtime** MI `AZURE_CLIENT_ID` (wrong — for lab only)
3. Observe:
   - `AADManagedIdentitySignInLogs` — `FederatedCredentialId` populated
   - Key Vault `AzureDiagnostics` — `SecretGet` events
   - Defender alert (if enabled)

## Response drill

Follow `../teladoc-azure-security-discussion.md` runbook or parent submission runbook:

```bash
# Contain
az identity federated-credential list -g <rg> -n <runtime-mi-name> -o json > evidence.json
az identity federated-credential delete -g <rg> -n <runtime-mi-name> --name github-pr-misconfig-unsafe
az functionapp stop -g <rg> -n <func-name>
```

## Revert

```bash
terraform -chdir=terraform apply -var="simulate_misconfig=false" -auto-approve
```

## Investigate with KQL

Use queries in `kql/investigation-*.kql` — update time range and resource names.
