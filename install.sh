#!/usr/bin/env sh
# Kling AI Official One-Line Installer (macOS / Linux)
# Installs @klingai/plugin-global (default) or @klingai/plugin-cn with automatic
# non-sudo fallback to $HOME/.local when global npm write access is unavailable.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/klingai-tech/skills/main/install.sh | sh
#   curl -fsSL https://raw.githubusercontent.com/klingai-tech/skills/main/install.sh | sh -s -- --region cn
#   curl -fsSL https://raw.githubusercontent.com/klingai-tech/skills/main/install.sh | sh -s -- --cli --region global

set -eu

REGION="global"
MODE="plugin"
PREFIX=""

while [ "$#" -gt 0 ]; do
  case "$1" in
    --region)
      REGION="${2:-global}"
      shift 2
      ;;
    --region=*)
      REGION="${1#*=}"
      shift
      ;;
    --cn)
      REGION="cn"
      shift
      ;;
    --global)
      REGION="global"
      shift
      ;;
    --cli)
      MODE="cli"
      shift
      ;;
    --plugin)
      MODE="plugin"
      shift
      ;;
    --prefix)
      PREFIX="${2:-}"
      shift 2
      ;;
    --prefix=*)
      PREFIX="${1#*=}"
      shift
      ;;
    -h|--help)
      echo "Usage: install.sh [--region global|cn] [--plugin|--cli] [--prefix DIR]"
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

case "$REGION" in
  cn|global) ;;
  *)
    echo "Invalid --region '$REGION' (expected 'global' or 'cn')." >&2
    exit 1
    ;;
esac

if ! command -v node >/dev/null 2>&1 || ! command -v npm >/dev/null 2>&1; then
  echo "Error: Node.js (>= 18.17 / 20.3) and npm are required." >&2
  echo "Install Node.js from https://nodejs.org/ or via Homebrew: brew install node" >&2
  exit 1
fi

PKG="@klingai/${MODE}-${REGION}@latest"
BIN="kling-plugin"
[ "$MODE" = "cli" ] && BIN="kling"

echo "[kling] Installing ${PKG} ..."

if [ -n "$PREFIX" ]; then
  mkdir -p "$PREFIX"
  npm install -g --prefix "$PREFIX" "$PKG" --registry=https://registry.npmjs.org/
  BIN_DIR="${PREFIX}/bin"
else
  if npm install -g "$PKG" --registry=https://registry.npmjs.org/ 2>/dev/null; then
    BIN_DIR="$(npm prefix -g)/bin"
  else
    FALLBACK_PREFIX="${HOME}/.local"
    echo "[kling] Global npm prefix is not writable; falling back to ${FALLBACK_PREFIX} (no sudo required)..."
    mkdir -p "$FALLBACK_PREFIX"
    npm install -g --prefix "$FALLBACK_PREFIX" "$PKG" --registry=https://registry.npmjs.org/
    BIN_DIR="${FALLBACK_PREFIX}/bin"
  fi
fi

echo "[kling] Installed ${PKG}."
if command -v "$BIN" >/dev/null 2>&1; then
  "$BIN" --version || true
else
  echo "[kling] Add ${BIN_DIR} to your PATH to run '${BIN}':"
  echo "  export PATH=\"${BIN_DIR}:\$PATH\""
fi
echo "[kling] Next step: run '${BIN} login' to authorize your Kling AI account."
