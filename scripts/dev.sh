#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export PGLITE_DATA_DIR="${PGLITE_DATA_DIR:-$ROOT/packages/orang-agent/.eliza/pglite}"
cd "$ROOT"
echo "Starting Eliza sidecar on http://127.0.0.1:8765 (set OPENROUTER_API_KEY in packages/orang-agent/.env)"
npm run agent:dev
