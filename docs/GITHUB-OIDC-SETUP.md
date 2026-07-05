# GitHub OIDC Setup

## 1. Push this repo to your GitHub account

```bash
gh repo create azure-workload-identity-lab --public --source=. --push
```

## 2. Create GitHub environment

1. Repo → **Settings** → **Environments** → **New environment**
2. Name: `production` (must match `github_environment` in terraform.tfvars — **case-sensitive**)
3. Enable **Required reviewers** (recommended for demo)

## 3. Configure repository secrets

After `terraform apply`, run:

```bash
terraform -chdir=terraform output github_secrets_to_configure
```

| Secret | Source |
|--------|--------|
| `AZURE_CLIENT_ID` | deploy MI client ID |
| `AZURE_CI_CLIENT_ID` | ci MI client ID |
| `AZURE_TENANT_ID` | your tenant |
| `AZURE_SUBSCRIPTION_ID` | your subscription |
| `SQL_ADMIN_PASSWORD` | same as terraform.tfvars |

## 4. Org / repo in workflows

No repository variable is required. Workflows pass `github.repository_owner` and `github.event.repository.name` to Terraform as `TF_VAR_github_org` / `TF_VAR_github_repo`.

## 5. Federated credential subject

Terraform creates this automatically on the **deploy** MI:

```
repo:vamdevz/azure-workload-identity-lab:environment:production
```

Microsoft docs: https://learn.microsoft.com/en-us/azure/developer/github/connect-from-azure-openid-connect

## 6. Test workflows

- **Production deploy:** push to `main` → `.github/workflows/terraform-deploy.yml`
- **CI / PR:** open PR → `.github/workflows/ci-build.yml` (uses CI MI only)

## Identity separation (key lesson)

| Identity | Used by | Data access |
|----------|---------|-------------|
| `mi-*-runtime` | Function App | KV, Storage, SQL, App Config, Service Bus |
| `mi-*-deploy` | GitHub `environment: production` | RG Contributor (deploy) |
| `mi-*-ci` | PR workflows | None by design |

**Never** use the runtime MI client ID in PR workflows.
