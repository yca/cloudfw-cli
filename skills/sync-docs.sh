#!/usr/bin/env bash
set -euo pipefail

# Syncs all agent skill folders under skills/ (e.g. cloudfw, cloudfw-testing)
# into services/docs-site/docs/public/skills/ so the published docs site always
# serves the latest agent skill files.
#
# Usage:
#   ./skills/sync-docs.sh          # copy skills/*/ into docs-site
#   ./skills/sync-docs.sh --check  # verify directories are identical (CI)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
DST_ROOT="${REPO_ROOT}/services/docs-site/docs/public/skills"

SKILLS=(cloudfw cloudfw-testing)

if [[ "${1:-}" == "--check" ]]; then
  for skill in "${SKILLS[@]}"; do
    src="${REPO_ROOT}/skills/${skill}"
    dst="${DST_ROOT}/${skill}"
    if ! diff -ru "${src}" "${dst}"; then
      echo "Error: ${dst} is out of sync with ${src}. Run ./skills/sync-docs.sh" >&2
      exit 1
    fi
  done
  echo "OK: docs-site agent skills (${SKILLS[*]}) are in sync."
  exit 0
fi

for skill in "${SKILLS[@]}"; do
  src="${REPO_ROOT}/skills/${skill}"
  dst="${DST_ROOT}/${skill}"
  rm -rf "${dst}"
  mkdir -p "${dst}"
  cp -r "${src}/." "${dst}/"
  echo "Synced ${src} -> ${dst}"
done
