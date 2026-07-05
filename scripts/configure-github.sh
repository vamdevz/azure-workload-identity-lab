#!/usr/bin/env bash
# Creates GitHub production environment + repository secrets from terraform output.
# Run AFTER: az login && ./scripts/setup-lab.sh (terraform apply completed)

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${ROOT_DIR}/terraform"

if [[ -f "${ROOT_DIR}/.env" ]]; then
  # shellcheck disable=SC1091
  source "${ROOT_DIR}/.env"
fi

GITHUB_ORG="${GITHUB_ORG:-vamdevz}"
GITHUB_REPO="${GITHUB_REPO:-azure-workload-identity-lab}"
REPO="${GITHUB_ORG}/${GITHUB_REPO}"

if [[ ! -f "${TF_DIR}/terraform.tfstate" ]] && [[ ! -f "${TF_DIR}/.terraform/terraform.tfstate" ]]; then
  echo "ERROR: No terraform state found. Run ./scripts/setup-lab.sh first."
  exit 1
fi

echo "==> Reading terraform outputs"
SECRETS_JSON=$(terraform -chdir="${TF_DIR}" output -json github_secrets_to_configure)
SQL_PASSWORD=$(grep -E '^\s*sql_admin_password\s*=' "${TF_DIR}/terraform.tfvars" | sed 's/.*=\s*"\(.*\)"/\1/')

AZURE_CLIENT_ID=$(echo "${SECRETS_JSON}" | jq -r '.AZURE_CLIENT_ID')
AZURE_CI_CLIENT_ID=$(echo "${SECRETS_JSON}" | jq -r '.AZURE_CI_CLIENT_ID')
AZURE_TENANT_ID=$(echo "${SECRETS_JSON}" | jq -r '.AZURE_TENANT_ID')
AZURE_SUBSCRIPTION_ID=$(echo "${SECRETS_JSON}" | jq -r '.AZURE_SUBSCRIPTION_ID')

if [[ "${AZURE_CLIENT_ID}" == "null" || -z "${AZURE_CLIENT_ID}" ]]; then
  echo "ERROR: terraform outputs empty — did apply succeed?"
  exit 1
fi

echo "==> Verify GitHub repo exists: ${REPO}"
gh repo view "${REPO}" >/dev/null

echo "==> Create production environment (if missing)"
gh api "repos/${REPO}/environments/production" -X PUT --input - <<EOF
{
  "wait_timer": 0,
  "deployment_branch_policy": {
    "protected_branches": true,
    "custom_branch_policies": false
  }
}
EOF

echo "==> Set repository secrets"
gh secret set AZURE_CLIENT_ID       --repo "${REPO}" --body "${AZURE_CLIENT_ID}"
gh secret set AZURE_CI_CLIENT_ID    --repo "${REPO}" --body "${AZURE_CI_CLIENT_ID}"
gh secret set AZURE_TENANT_ID       --repo "${REPO}" --body "${AZURE_TENANT_ID}"
gh secret set AZURE_SUBSCRIPTION_ID --repo "${REPO}" --body "${AZURE_SUBSCRIPTION_ID}"
gh secret set SQL_ADMIN_PASSWORD    --repo "${REPO}" --body "${SQL_PASSWORD}"

echo "==> Set repository variable (optional demo flag)"
gh variable set DEMO_MODE --repo "${REPO}" --body "false" 2>/dev/null || true

echo ""
echo "Done. GitHub configured:"
echo "  Environment: production"
echo "  Secrets:     AZURE_CLIENT_ID, AZURE_CI_CLIENT_ID, AZURE_TENANT_ID, AZURE_SUBSCRIPTION_ID, SQL_ADMIN_PASSWORD"
echo "  Variable:    GITHUB_ORG=${GITHUB_ORG}"
echo ""
echo "Deploy MI client ID: ${AZURE_CLIENT_ID}"
echo "CI MI client ID:     ${AZURE_CI_CLIENT_ID}"
echo ""
echo "Optional: add yourself as required reviewer on production environment in GitHub UI."
