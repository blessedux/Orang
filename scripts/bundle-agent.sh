#!/usr/bin/env bash
set -euo pipefail
# Produces a self-contained folder you can add to an Xcode target’s “Copy Bundle Resources”
# and launch with `node dist/index.js` from the copied location (not wired automatically in SPM).
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$ROOT/apps/orang-macos/BundledAgent}"
cd "$ROOT"
npm run agent:build -w @orang/agent
rm -rf "$OUT"
mkdir -p "$OUT"
cp -R "$ROOT/packages/orang-agent/dist" "$OUT/dist"
cp "$ROOT/packages/orang-agent/package.json" "$OUT/package.json"
cp "$ROOT/packages/orang-agent/.env.example" "$OUT/.env.example"
(cd "$OUT" && npm install --omit=dev)
echo "Bundled agent at $OUT"
