#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${ROOT_DIR}/terraform"

if [[ -f "${ROOT_DIR}/.env" ]]; then
  # shellcheck disable=SC1091
  source "${ROOT_DIR}/.env"
fi

: "${AZURE_SUBSCRIPTION_ID:?Set AZURE_SUBSCRIPTION_ID in .env}"
: "${AZURE_TENANT_ID:?Set AZURE_TENANT_ID in .env}"

echo "==> Azure login check"
az account show >/dev/null 2>&1 || az login
az account set --subscription "${AZURE_SUBSCRIPTION_ID}"

if [[ ! -f "${TF_DIR}/terraform.tfvars" ]]; then
  echo "==> Creating terraform.tfvars from example"
  cp "${TF_DIR}/terraform.tfvars.example" "${TF_DIR}/terraform.tfvars"
  echo "    Edit ${TF_DIR}/terraform.tfvars with your subscription, tenant, github_org, sql password"
  exit 1
fi

echo "==> Terraform init"
terraform -chdir="${TF_DIR}" init

echo "==> Terraform apply"
terraform -chdir="${TF_DIR}" apply

echo "==> Outputs"
terraform -chdir="${TF_DIR}" output

echo ""
echo "Next steps:"
echo "  1. Configure GitHub secrets (see: terraform output github_secrets_to_configure)"
echo "  2. Create GitHub environment 'production' with required reviewers"
echo "  3. Run: ./scripts/post-deploy-sql.sh"
echo "  4. Test: curl https://\$(terraform -chdir=terraform output -raw function_app_default_hostname)/api/health"
