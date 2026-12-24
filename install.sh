#!/usr/bin/env sh
# Kling AI Official One-Line Installer (macOS / Linux)
# Installs standalone CLI (@klingai/cli-cn / @klingai/cli-global, default)
# or Universal Plugin (@klingai/plugin-cn / @klingai/plugin-global, via --plugin).
#
# Region MUST be specified explicitly (--region cn or --region global) so the
# installer never guesses the user's account region.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/klingai-tech/skills/main/install.sh | sh -s -- --region global
#   curl -fsSL https://raw.githubusercontent.com/klingai-tech/skills/main/install.sh | sh -s -- --region cn
#   curl -fsSL https://raw.githubusercontent.com/klingai-tech/skills/main/install.sh | sh -s -- --region global --plugin

set -eu

REGION=""
MODE="cli"
PREFIX=""

while [ "$#" -gt 0 ]; do
  case "$1" in
    --region)
      REGION="${2:-}"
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
      echo "Usage: install.sh --region <cn|global> [--cli|--plugin] [--prefix DIR]"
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
  "")
    echo "Error: --region <cn|global> is required (do not guess account region)." >&2
    echo "Usage: install.sh --region <cn|global> [--cli|--plugin] [--prefix DIR]" >&2
    exit 1
    ;;
  *)
    echo "Error: invalid --region '$REGION' (expected 'cn' or 'global')." >&2
    exit 1
    ;;
esac

if ! command -v node >/dev/null 2>&1 || ! command -v npm >/dev/null 2>&1; then
  echo "Error: Node.js (>= 18.17 / 20.3) and npm are required." >&2
  echo "Install Node.js from https://nodejs.org/ or via Homebrew: brew install node" >&2
  exit 1
fi

PKG="@klingai/${MODE}-${REGION}@latest"
BIN="kling"
[ "$MODE" = "plugin" ] && BIN="kling-plugin"

echo "[kling] Installing ${PKG} ..."

ERR_LOG="$(mktemp "${TMPDIR:-/tmp}/kling-install-err.XXXXXX")"
trap 'rm -f "$ERR_LOG"' EXIT

if [ -n "$PREFIX" ]; then
  mkdir -p "$PREFIX"
  npm install -g --prefix "$PREFIX" "$PKG" --registry=https://registry.npmjs.org/
  BIN_DIR="${PREFIX}/bin"
else
  if npm install -g "$PKG" --registry=https://registry.npmjs.org/ 2>"$ERR_LOG"; then
    BIN_DIR="$(npm prefix -g)/bin"
  else
    if grep -qiE "EACCES|EPERM|permission denied|not writable|access denied" "$ERR_LOG"; then
      FALLBACK_PREFIX="${HOME}/.local"
      echo "[kling] Global npm prefix is not writable; falling back to ${FALLBACK_PREFIX} (no sudo required)..."
      mkdir -p "$FALLBACK_PREFIX"
      npm install -g --prefix "$FALLBACK_PREFIX" "$PKG" --registry=https://registry.npmjs.org/
      BIN_DIR="${FALLBACK_PREFIX}/bin"
    else
      cat "$ERR_LOG" >&2
      echo "[kling] Installation failed (not a permission error; check network/registry output above)." >&2
      exit 1
    fi
  fi
fi

echo "[kling] Installed ${PKG}."
if [ "$MODE" = "plugin" ]; then
  PLUGIN_INSTALLER="${BIN_DIR}/plugin-${REGION}"
  if [ -x "$PLUGIN_INSTALLER" ]; then
    "$PLUGIN_INSTALLER" install
  fi
fi
INSTALLED_BIN="${BIN_DIR}/${BIN}"
if [ -x "$INSTALLED_BIN" ]; then
  "$INSTALLED_BIN" --version || true
elif [ -x "${HOME}/.kling/bin/${BIN}" ]; then
  "${HOME}/.kling/bin/${BIN}" --version || true
elif command -v "$BIN" >/dev/null 2>&1; then
  "$BIN" --version || true
fi

case ":${PATH}:" in
  *":${BIN_DIR}:"*) ;;
  *)
    echo "[kling] Add ${BIN_DIR} to your PATH to run '${BIN}' directly:"
    echo "  export PATH=\"${BIN_DIR}:\$PATH\""
    ;;
esac
echo "[kling] Next step: run '${BIN} login' to authorize your Kling AI account (no credits consumed)."
