#!/usr/bin/env bash
set -euo pipefail

ENDPOINT="${ENDPOINT:-http://127.0.0.1:8000}"
MODEL="${MODEL:-}"
test -n "$MODEL" || { echo "FAIL: set MODEL." >&2; exit 1; }

models="$(curl --fail --silent --show-error "$ENDPOINT/v1/models")"
printf '%s' "$models" | grep -Fq "\"$MODEL\"" || {
  echo "FAIL: $MODEL is not present in /v1/models." >&2
  exit 1
}

response="$(curl --fail --silent --show-error \
  -H 'Content-Type: application/json' \
  -d "{\"model\":\"$MODEL\",\"messages\":[{\"role\":\"user\",\"content\":\"Reply with exactly READY\"}],\"temperature\":0,\"max_tokens\":8}" \
  "$ENDPOINT/v1/chat/completions")"

printf '%s' "$response" | grep -Fq 'READY' || {
  echo "FAIL: the endpoint did not return READY." >&2
  exit 1
}

echo "PASS: model identity and basic generation."
