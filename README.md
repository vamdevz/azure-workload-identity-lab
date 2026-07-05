# Lab Guide — azure-workload-identity-lab

Hands-on lab for **secret-less Azure workloads**, **GitHub OIDC federation**, and **incident response** (Teladoc-style scenario).

## What this lab deploys

| Resource | Purpose |
|----------|---------|
| 3 user-assigned MIs | runtime (Function), deploy (GitHub prod), ci (GitHub PR) |
| Federated credential | `repo:<org>/<repo>:environment:production` on deploy MI |
| Key Vault | Demo secrets + audit logs |
| Storage | Audit log container + Function storage |
| Azure SQL | PatientDB (Entra auth for MI) |
| App Configuration | `PatientQuery:MaxRecords` |
| Service Bus | `patient-events` queue |
| Function App | Python — `DefaultAzureCredential`, no secrets |
| Log Analytics + Sentinel | Detection / investigation queries |

**Estimated cost:** ~$30–80/month if left running (SQL Basic + Service Bus + Function consumption). Run `scripts/destroy-lab.sh` when done.

## Prerequisites

- Azure subscription (Owner or Contributor + User Access Administrator)
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli)
- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- [jq](https://jqlang.github.io/jq/) (optional)
- GitHub account (public repo)

## Quick start (local Terraform)

```bash
cp .env.example .env
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
# Edit both files with your subscription, tenant, github_org, sql password

az login
az account set --subscription "<your-subscription-id>"

chmod +x scripts/*.sh
./scripts/setup-lab.sh
./scripts/post-deploy-sql.sh

# Test the function
curl "https://$(terraform -chdir=terraform output -raw function_app_default_hostname)/api/health"
```

## GitHub OIDC deploy path

See [docs/GITHUB-OIDC-SETUP.md](docs/GITHUB-OIDC-SETUP.md).

### Interview demo (no Azure required)

If your subscription is disabled, bootstrap GitHub only:

```bash
./scripts/configure-github-demo.sh
```

See [docs/GITHUB-DEMO-SETUP.md](docs/GITHUB-DEMO-SETUP.md) for what to walk through in the interview.

## Sentinel & KQL

See [docs/SENTINEL-SETUP.md](docs/SENTINEL-SETUP.md).

## Incident simulation (Part 3)

See [docs/INCIDENT-SIMULATION.md](docs/INCIDENT-SIMULATION.md).

## Repository layout

```
├── terraform/           Infrastructure (parameterized — no hardcoded tenant/sub)
├── function/            Python Function App (secret-less)
├── .github/workflows/   OIDC pipelines
├── policies/            Azure Policy definitions
├── kql/                 Sentinel / investigation queries
├── scripts/             Setup, SQL config, incident sim, destroy
└── docs/                Detailed guides
```

## Push to GitHub

```bash
cd Demo
git init
git add .
git commit -m "Initial commit: azure workload identity lab"
gh repo create azure-workload-identity-lab --public --source=. --push
```

Then configure GitHub secrets from `terraform output github_secrets_to_configure`.
