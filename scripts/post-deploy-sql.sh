#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${ROOT_DIR}/terraform"

RG=$(terraform -chdir="${TF_DIR}" output -raw resource_group_name)
SQL_SERVER=$(terraform -chdir="${TF_DIR}" output -raw sql_server_fqdn)
MI_NAME=$(terraform -chdir="${TF_DIR}" output -json runtime_managed_identity | jq -r '.name')

DB_NAME="PatientDB"

echo "==> Creating Entra ID user for managed identity in SQL database"
echo "    Server: ${SQL_SERVER}"
echo "    MI:     ${MI_NAME}"

# Requires sqlcmd — install: brew install sqlcmd  OR use Azure Data Studio
if ! command -v sqlcmd &>/dev/null; then
  echo "sqlcmd not found. Run manually in Azure Data Studio / SSMS as Entra admin:"
  echo "  CREATE USER [${MI_NAME}] FROM EXTERNAL PROVIDER;"
  echo "  ALTER ROLE db_datareader ADD MEMBER [${MI_NAME}];"
  exit 0
fi

sqlcmd -S "${SQL_SERVER}" -d "${DB_NAME}" -G -C -Q "
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = '${MI_NAME}')
  CREATE USER [${MI_NAME}] FROM EXTERNAL PROVIDER;
ALTER ROLE db_datareader ADD MEMBER [${MI_NAME}];
"

echo "==> SQL MI user configured"
