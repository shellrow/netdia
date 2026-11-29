#!/usr/bin/env bash
set -euo pipefail

# -------- config --------
APP_NAME="NetDia"
OUT_DIR_NAME="build"
# ------------------------

echo "== Resolve repo root =="

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$SCRIPT_DIR"
while [[ "$REPO_ROOT" != "/" ]]; do
  if [[ -d "$REPO_ROOT/src-tauri" ]] || [[ -f "$REPO_ROOT/Cargo.toml" ]]; then
    break
  fi
  REPO_ROOT="$(dirname "$REPO_ROOT")"
done

if [[ "$REPO_ROOT" == "/" ]]; then
  echo "Could not resolve repo root"
  exit 1
fi

echo "RepoRoot: $REPO_ROOT"

OUT_DIR="$REPO_ROOT/$OUT_DIR_NAME"
mkdir -p "$OUT_DIR"

echo "OutputDir: $OUT_DIR"

# -------- build --------
echo ""
echo "== Build (macOS) =="
[[ "$(uname -s)" == "Darwin" && "$(uname -m)" == "arm64" ]] || { echo "This script requires Apple Silicon macOS"; exit 1; }
cd "$REPO_ROOT"
# The release artifacts are packaged after Developer ID signing in build_dmg.sh.
cargo tauri build --bundles app --config '{"bundle":{"createUpdaterArtifacts":false}}'

APP_SRC="$REPO_ROOT/src-tauri/target/release/bundle/macos/${APP_NAME}.app"
APP_DST="$OUT_DIR/${APP_NAME}.app"
[[ -d "$APP_SRC" ]] || { echo "App not found: $APP_SRC" >&2; exit 1; }

rm -rf "$APP_DST"
cp -R "$APP_SRC" "$APP_DST"
echo "Built $APP_DST"
echo "Run scripts/macos/build_dmg.sh with --app and --out to create the signed DMG and updater artifacts."
