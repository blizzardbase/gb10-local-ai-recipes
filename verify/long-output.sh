#!/usr/bin/env bash
set -euo pipefail

ENDPOINT="${ENDPOINT:-http://127.0.0.1:8000}"
MODEL="${MODEL:-}"
OUTPUT="${OUTPUT:-long-output.json}"
test -n "$MODEL" || { echo "FAIL: set MODEL." >&2; exit 1; }

curl --fail --silent --show-error \
  -H 'Content-Type: application/json' \
  -d "{\"model\":\"$MODEL\",\"messages\":[{\"role\":\"user\",\"content\":\"Write at least 1200 words of coherent technical prose about two node GPU inference. Use plain English and complete paragraphs.\"}],\"temperature\":0.7,\"max_tokens\":2400,\"stream\":false}" \
  "$ENDPOINT/v1/chat/completions" > "$OUTPUT"

bytes="$(wc -c < "$OUTPUT" | tr -d ' ')"
test "$bytes" -gt 4000 || { echo "FAIL: output is unexpectedly short." >&2; exit 1; }

echo "Saved $bytes bytes to $OUTPUT."
echo "Read the complete output before accepting the server."
