#!/usr/bin/env bash
set -euo pipefail

REPO="RadixArk/Qwen3.8-27B-DSpark"
REVISION="923ed3a8572615643f0137e424e4ce4edd7f1cda"
MODEL_ROOT="${MODEL_ROOT:-/srv/models}"
DEST="${MODEL_ROOT}/Qwen3.8-27B-DSpark"
HF_BIN="${HF_BIN:-hf}"

command -v "$HF_BIN" >/dev/null 2>&1 || {
  echo "FAIL: Hugging Face hf command not found." >&2
  exit 1
}

mkdir -p "$MODEL_ROOT"
"$HF_BIN" download "$REPO" --revision "$REVISION" --local-dir "$DEST"

config="$DEST/config.json"
test -f "$config" || { echo "FAIL: $config is missing." >&2; exit 1; }

if grep -q '"DSparkDraftModel"' "$config"; then
  cp -n "$config" "$config.as-shipped"
  sed -i.bak 's/"DSparkDraftModel"/"Qwen3DSparkModel"/' "$config"
  rm -f "$config.bak"
fi

grep -q '"Qwen3DSparkModel"' "$config" || {
  echo "FAIL: the drafter architecture is not Qwen3DSparkModel." >&2
  exit 1
}

weights="$DEST/model.safetensors"
test -f "$weights" || { echo "FAIL: $weights is missing." >&2; exit 1; }

echo "PASS: the pinned DSpark drafter is ready."
