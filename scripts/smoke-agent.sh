#!/usr/bin/env bash
set -euo pipefail
BASE="${ORANG_AGENT_URL:-http://127.0.0.1:8765}"
echo "== GET $BASE/health"
curl -sfS "$BASE/health" | python3 -m json.tool 2>/dev/null || curl -sfS "$BASE/health"
echo ""
echo "== POST $BASE/turn (open downloads)"
curl -sfS -X POST "$BASE/turn" \
  -H "Content-Type: application/json" \
  -d '{"userText":"Please open my downloads folder","context":{}}' | python3 -m json.tool 2>/dev/null || curl -sfS -X POST "$BASE/turn" \
  -H "Content-Type: application/json" \
  -d '{"userText":"Please open my downloads folder","context":{}}'
echo ""
echo "OK — agent smoke tests passed."
