#!/usr/bin/env bash
set -euo pipefail

# One-line installer for the cloudfw CLI on Linux and macOS.
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/yca/cloudfw-cli/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/yca/cloudfw-cli/main/install.sh | CLOUDFW_VERSION=0.1.0 bash

REPO="yca/cloudfw-cli"
INSTALL_DIR="${CLOUDFW_INSTALL_DIR:-${HOME}/.local/bin}"
VERSION="${CLOUDFW_VERSION:-}"

OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH="$(uname -m)"

case "${OS}" in
  linux|darwin) ;;
  *)
    echo "Unsupported OS: ${OS}. Download Windows binaries from https://github.com/${REPO}/releases" >&2
    exit 1
    ;;
esac

case "${ARCH}" in
  x86_64|amd64) ARCH="amd64" ;;
  arm64|aarch64) ARCH="arm64" ;;
  *)
    echo "Unsupported architecture: ${ARCH}" >&2
    exit 1
    ;;
esac

if [[ -z "${VERSION}" ]]; then
  TAG="$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" | sed -n 's/.*"tag_name":[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
  if [[ -z "${TAG}" ]]; then
    echo "Error: could not determine latest release tag from GitHub." >&2
    exit 1
  fi
  VERSION="${TAG#v}"
  VERSION="${VERSION#cli-v}"
else
  VERSION="${VERSION#v}"
  TAG="v${VERSION}"
fi

ARCHIVE="cloudfw_${VERSION}_${OS}_${ARCH}.tar.gz"
BASE_URL="https://github.com/${REPO}/releases/download/${TAG}"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

echo "==> Downloading ${ARCHIVE} (${TAG})..."
curl -fsSL "${BASE_URL}/${ARCHIVE}" -o "${TMP_DIR}/${ARCHIVE}"
curl -fsSL "${BASE_URL}/SHA256SUMS.txt" -o "${TMP_DIR}/SHA256SUMS.txt"

echo "==> Verifying SHA-256 checksum..."
EXPECTED="$(grep "  ${ARCHIVE}\$" "${TMP_DIR}/SHA256SUMS.txt" | awk '{print $1}')"
if [[ -z "${EXPECTED}" ]]; then
  echo "Error: checksum entry for ${ARCHIVE} not found in SHA256SUMS.txt" >&2
  exit 1
fi

if command -v sha256sum >/dev/null 2>&1; then
  ACTUAL="$(sha256sum "${TMP_DIR}/${ARCHIVE}" | awk '{print $1}')"
else
  ACTUAL="$(shasum -a 256 "${TMP_DIR}/${ARCHIVE}" | awk '{print $1}')"
fi

if [[ "${ACTUAL}" != "${EXPECTED}" ]]; then
  echo "Error: checksum mismatch (expected ${EXPECTED}, got ${ACTUAL})" >&2
  exit 1
fi

tar -xzf "${TMP_DIR}/${ARCHIVE}" -C "${TMP_DIR}"
mkdir -p "${INSTALL_DIR}"
install -m 0755 "${TMP_DIR}/cloudfw" "${INSTALL_DIR}/cloudfw"

echo "==> Installed cloudfw v${VERSION} to ${INSTALL_DIR}/cloudfw"
if [[ ":${PATH}:" != *":${INSTALL_DIR}:"* ]]; then
  echo "Note: add ${INSTALL_DIR} to your PATH:"
  echo "  export PATH=\"${INSTALL_DIR}:\$PATH\""
fi
