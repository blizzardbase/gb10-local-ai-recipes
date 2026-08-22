#!/usr/bin/env bash
set -euo pipefail

REPO="deepseek-ai/DeepSeek-V4-Flash-0731"
REVISION="${DEEPSEEK_REVISION:-7872f01b1d1fe23eabc4c98b48bffcef5a386062}"
MODEL_ROOT="${MODEL_ROOT:-/srv/models}"
DEST="${MODEL_ROOT}/DeepSeek-V4-Flash-0731"
HF_BIN="${HF_BIN:-hf}"

command -v "$HF_BIN" >/dev/null 2>&1 || {
  echo "FAIL: Hugging Face hf command not found." >&2
  exit 1
}

mkdir -p "$MODEL_ROOT"
"$HF_BIN" download "$REPO" --revision "$REVISION" --local-dir "$DEST"

metadata_dir="$DEST/.cache/huggingface/download"
checked=0
while IFS= read -r metadata; do
  got="$(sed -n '1p' "$metadata")"
  if [ "$got" != "$REVISION" ]; then
    echo "FAIL: $(basename "$metadata") came from revision $got." >&2
    exit 1
  fi
  checked=$((checked + 1))
done < <(find "$metadata_dir" -name '*.metadata' -type f 2>/dev/null)

if [ "$checked" -eq 0 ]; then
  echo "FAIL: no download metadata exists, so the revision is unverified." >&2
  exit 1
fi

echo "PASS: compared $checked metadata files with $REVISION."
