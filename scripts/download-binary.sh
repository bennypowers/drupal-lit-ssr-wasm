#!/usr/bin/env bash
set -euo pipefail

# Download the lit-ssr binary for the current platform (or a specified one).
# Usage: ./scripts/download-binary.sh [version] [platform]
# Example: ./scripts/download-binary.sh v0.0.1 linux-x64

VERSION="${1:-v0.0.1}"
PLATFORM="${2:-}"
BIN_DIR="web/modules/custom/lit_ssr_wasm/bin"

if [[ -z "$PLATFORM" ]]; then
  OS="$(uname -s)"
  ARCH="$(uname -m)"

  case "$OS" in
    Linux)  PLATFORM_OS="linux" ;;
    Darwin) PLATFORM_OS="darwin" ;;
    MINGW*|MSYS*|CYGWIN*) PLATFORM_OS="win32" ;;
    *) echo "Unsupported OS: $OS" >&2; exit 1 ;;
  esac

  case "$ARCH" in
    x86_64|amd64) PLATFORM_ARCH="x64" ;;
    aarch64|arm64) PLATFORM_ARCH="arm64" ;;
    *) echo "Unsupported architecture: $ARCH" >&2; exit 1 ;;
  esac

  PLATFORM="${PLATFORM_OS}-${PLATFORM_ARCH}"
fi

BINARY="lit-ssr-${PLATFORM}"
URL="https://github.com/bennypowers/lit-ssr-wasm/releases/download/${VERSION}/${BINARY}"

echo "Downloading ${BINARY} (${VERSION})..."
mkdir -p "$BIN_DIR"
curl -fsSL "$URL" -o "${BIN_DIR}/${BINARY}"
chmod +x "${BIN_DIR}/${BINARY}"
echo "Installed to ${BIN_DIR}/${BINARY}"
