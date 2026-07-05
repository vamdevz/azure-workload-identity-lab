#!/usr/bin/env bash
# GitHub-only bootstrap for interview demo — NO Azure / Terraform required.
# Creates production environment + placeholder secrets so you can walk through
# repo structure, workflows, and OIDC wiring on GitHub.
#
# After Azure subscription is enabled:
#   ./scripts/setup-lab.sh && ./scripts/configure-github.sh
# (replaces placeholders with real managed identity client IDs)

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ -f "${ROOT_DIR}/.env" ]]; then
  # shellcheck disable=SC1091
  source "${ROOT_DIR}/.env"
fi

GITHUB_ORG="${GITHUB_ORG:-vamdevz}"
GITHUB_REPO="${GITHUB_REPO:-azure-workload-identity-lab}"
REPO="${GITHUB_ORG}/${GITHUB_REPO}"

# Placeholder MI client IDs — valid GUID format, not real Azure identities
AZURE_CLIENT_ID="${DEMO_DEPLOY_MI_CLIENT_ID:-a1111111-1111-4111-8111-111111111111}"
AZURE_CI_CLIENT_ID="${DEMO_CI_MI_CLIENT_ID:-b2222222-2222-4222-8222-222222222222}"
AZURE_TENANT_ID="${AZURE_TENANT_ID:-00000000-0000-0000-0000-000000000000}"
AZURE_SUBSCRIPTION_ID="${AZURE_SUBSCRIPTION_ID:-00000000-0000-0000-0000-000000000000}"
SQL_ADMIN_PASSWORD="${DEMO_SQL_PASSWORD:-Lab-Placeholder-Only-123!}"

echo "==> GitHub demo bootstrap (no Azure required)"
echo "    Repo: ${REPO}"
gh repo view "${REPO}" >/dev/null

echo "==> Create production environment"
gh api "repos/${REPO}/environments/production" -X PUT --input - <<EOF
{
  "wait_timer": 0,
  "deployment_branch_policy": {
    "protected_branches": true,
    "custom_branch_policies": false
  }
}
EOF

echo "==> Set repository secrets (PLACEHOLDER values for demo)"
gh secret set AZURE_CLIENT_ID       --repo "${REPO}" --body "${AZURE_CLIENT_ID}"
gh secret set AZURE_CI_CLIENT_ID    --repo "${REPO}" --body "${AZURE_CI_CLIENT_ID}"
gh secret set AZURE_TENANT_ID       --repo "${REPO}" --body "${AZURE_TENANT_ID}"
gh secret set AZURE_SUBSCRIPTION_ID --repo "${REPO}" --body "${AZURE_SUBSCRIPTION_ID}"
gh secret set SQL_ADMIN_PASSWORD    --repo "${REPO}" --body "${SQL_ADMIN_PASSWORD}"

echo "==> Set repository variables"
gh variable set DEMO_MODE --repo "${REPO}" --body "true"

echo ""
echo "Done — GitHub ready for interview walkthrough:"
echo "  https://github.com/${REPO}/settings/environments"
echo "  https://github.com/${REPO}/settings/secrets/actions"
echo ""
echo "Placeholder deploy MI: ${AZURE_CLIENT_ID}"
echo "Placeholder CI MI:     ${AZURE_CI_CLIENT_ID}"
echo ""
echo "Workflows will NOT authenticate to Azure until you run:"
echo "  ./scripts/setup-lab.sh && ./scripts/configure-github.sh"
