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
az account set --subscription "${AZURE_SUBSCRIPTION_ID:-$(az account show --query id -o tsv)}"

if [[ ! -f "${TF_DIR}/terraform.tfvars" ]]; then
  echo "==> Creating terraform.tfvars from example"
  cp "${TF_DIR}/terraform.tfvars.example" "${TF_DIR}/terraform.tfvars"
fi

# Auto-fill subscription/tenant from az cli if still placeholders
SUB_ID=$(az account show --query id -o tsv)
TENANT_ID=$(az account show --query tenantId -o tsv)
if grep -q '00000000-0000-0000-0000-000000000000' "${TF_DIR}/terraform.tfvars" 2>/dev/null; then
  echo "==> Updating terraform.tfvars with current az account subscription/tenant"
  sed -i '' "s/subscription_id = \"00000000-0000-0000-0000-000000000000\"/subscription_id = \"${SUB_ID}\"/" "${TF_DIR}/terraform.tfvars"
  sed -i '' "s/tenant_id       = \"00000000-0000-0000-0000-000000000000\"/tenant_id       = \"${TENANT_ID}\"/" "${TF_DIR}/terraform.tfvars"
fi

echo "==> Terraform init"
terraform -chdir="${TF_DIR}" init

echo "==> Terraform apply"
terraform -chdir="${TF_DIR}" apply

echo "==> Outputs"
terraform -chdir="${TF_DIR}" output

echo "Next steps:"
echo "  1. Run: ./scripts/configure-github.sh"
echo "  2. Create GitHub environment 'production' — or use configure-github.sh (does both)"
echo "  3. Run: ./scripts/post-deploy-sql.sh"
echo "  4. Test: curl https://\$(terraform -chdir=terraform output -raw function_app_default_hostname)/api/health"
