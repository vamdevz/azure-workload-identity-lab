#!/usr/bin/env bash
set -euo pipefail

# Enables the unsafe pull_request federated credential for incident-response practice.
# WARNING: Lab only — simulates the Teladoc Part 3 attack scenario.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${ROOT_DIR}/terraform"

echo "==> Applying terraform with simulate_misconfig=true"
terraform -chdir="${TF_DIR}" apply \
  -var="simulate_misconfig=true" \
  -auto-approve

echo ""
echo "Misconfiguration enabled: runtime MI now trusts pull_request subject."
echo "Practice: open a PR, run workflow with id-token:write + runtime MI client ID."
echo "Revert: terraform apply -var='simulate_misconfig=false' -auto-approve"
