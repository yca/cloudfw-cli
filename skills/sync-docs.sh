#!/usr/bin/env bash
set -euo pipefail

# Syncs skills/cloudfw/ into services/docs-site/docs/public/skills/cloudfw/
# so the published docs site always serves the latest agent skill files.
#
# Usage:
#   ./skills/sync-docs.sh          # copy skills/cloudfw/ into docs-site
#   ./skills/sync-docs.sh --check  # verify both directories are identical (CI)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SRC_DIR="${REPO_ROOT}/skills/cloudfw"
DST_DIR="${REPO_ROOT}/services/docs-site/docs/public/skills/cloudfw"

if [[ "${1:-}" == "--check" ]]; then
  if ! diff -ru "${SRC_DIR}" "${DST_DIR}"; then
    echo "Error: services/docs-site/docs/public/skills/cloudfw is out of sync with skills/cloudfw. Run ./skills/sync-docs.sh" >&2
    exit 1
  fi
  echo "OK: docs-site agent skills are in sync with skills/cloudfw."
  exit 0
fi

rm -rf "${DST_DIR}"
mkdir -p "${DST_DIR}"
cp -r "${SRC_DIR}/." "${DST_DIR}/"
echo "Synced ${SRC_DIR} -> ${DST_DIR}"
