#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${ROOT_DIR}/terraform"

read -r -p "Destroy all lab resources? [y/N] " confirm
[[ "${confirm}" == "y" || "${confirm}" == "Y" ]] || exit 0

terraform -chdir="${TF_DIR}" destroy -auto-approve
rm -f "${ROOT_DIR}/function.zip"
echo "Lab destroyed."
