# GitHub Demo Setup (No Azure Required)

Use this for **interview walkthrough** when your Azure subscription is disabled or not yet deployed.

## One command

```bash
./scripts/configure-github-demo.sh
```

## What it creates

| Item | Value |
|------|-------|
| Environment | `production` |
| Secret `AZURE_CLIENT_ID` | Placeholder deploy MI GUID |
| Secret `AZURE_CI_CLIENT_ID` | Placeholder CI MI GUID |
| Secret `AZURE_TENANT_ID` | From `.env` (your tenant) |
| Secret `AZURE_SUBSCRIPTION_ID` | From `.env` (your subscription) |
| Secret `SQL_ADMIN_PASSWORD` | Placeholder password |
| Variable `DEMO_MODE` | `true` |

Org name in Terraform is taken from `github.repository_owner` in the workflow (no extra variable needed).

## What you can show in the interview

1. **Settings → Environments → production** — branch policy, reviewers (optional)
2. **Settings → Secrets and variables → Actions** — OIDC secrets wired
3. **`.github/workflows/terraform-deploy.yml`** — `environment: production`, `id-token: write`, `azure/login@v2`
4. **`.github/workflows/ci-build.yml`** — separate CI identity, PR trigger
5. **`terraform/identity.tf`** — federated credential subject matches `repo:vamdevz/azure-workload-identity-lab:environment:production`

## What won't work yet

- Workflow runs that call `azure/login` will **fail** at token exchange (placeholder client IDs)
- That's expected — explain: *"Secrets are wired; Azure MIs are created on first terraform apply"*

## After Azure is enabled

```bash
./scripts/setup-lab.sh
./scripts/configure-github.sh   # replaces placeholders with real MI client IDs
gh variable delete DEMO_MODE --repo vamdevz/azure-workload-identity-lab
```
