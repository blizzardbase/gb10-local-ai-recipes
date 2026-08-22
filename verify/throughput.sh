#!/usr/bin/env bash
set -euo pipefail

ENDPOINT="${ENDPOINT:-http://127.0.0.1:8000}"
MODEL="${MODEL:-}"
MAX_TOKENS="${MAX_TOKENS:-512}"
test -n "$MODEL" || { echo "FAIL: set MODEL." >&2; exit 1; }

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

start_ns="$(date +%s%N)"
curl --fail --silent --show-error \
  -H 'Content-Type: application/json' \
  -d "{\"model\":\"$MODEL\",\"messages\":[{\"role\":\"user\",\"content\":\"Write a clear technical explanation of tensor parallel model serving.\"}],\"temperature\":0,\"max_tokens\":$MAX_TOKENS,\"stream\":false}" \
  "$ENDPOINT/v1/chat/completions" > "$tmp"
end_ns="$(date +%s%N)"

tokens="$(sed -n 's/.*\"completion_tokens\":\([0-9][0-9]*\).*/\1/p' "$tmp" | head -1)"
test -n "$tokens" || { echo "FAIL: completion_tokens is missing." >&2; exit 1; }

elapsed_ms=$(( (end_ns - start_ns) / 1000000 ))
test "$elapsed_ms" -gt 0 || { echo "FAIL: invalid elapsed time." >&2; exit 1; }

rate="$(awk -v t="$tokens" -v ms="$elapsed_ms" 'BEGIN { printf "%.1f", t * 1000 / ms }')"
echo "completion tokens: $tokens"
echo "wall time ms: $elapsed_ms"
echo "single stream tokens per second: $rate"
echo "Count source: server usage field."
