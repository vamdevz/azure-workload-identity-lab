#!/usr/bin/env bash
# Run AFTER re-enabling subscription in Azure Portal.
# Completes cleanup that failed while subscription was read-only.

set -euo pipefail

RG="vamdevtest"
DOCKER_RG="docker-rg"

echo "==> Deallocate VMs"
az vm deallocate -g "$RG" -n DC01 || true
az vm deallocate -g "$RG" -n vammyubuntu || true

echo "==> Delete private endpoints"
for pe in vamdev-pe pe-for-storage-account pe-to-dc01; do
  az network private-endpoint delete -g "$RG" -n "$pe" 2>/dev/null || echo "  skip or gone: $pe"
done

echo "==> Delete AI Foundry / Cognitive Services"
az cognitiveservices account delete -g "$DOCKER_RG" -n vamdev-test-foundary-pr-resource 2>/dev/null || echo "  skip or gone"

echo "==> Delete Foundry Log Analytics (optional)"
az monitor log-analytics workspace delete -g "$DOCKER_RG" -n vamdev-test-foundary-pr-resource-logs 2>/dev/null || echo "  skip or gone"

echo "==> Delete unused ACR in docker-rg (optional)"
az acr delete -g "$DOCKER_RG" -n vamdevacr123 2>/dev/null || echo "  skip or gone"

echo "==> Verify AKS gone"
az aks list -g "$RG" -o table || true

echo "Done. Check portal: Subscriptions -> Cost Management"
