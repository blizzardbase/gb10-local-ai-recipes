#!/usr/bin/env bash
set -euo pipefail

CONFIG_FILE="${CONFIG_FILE:-}"
test -n "$CONFIG_FILE" || { echo "FAIL: set CONFIG_FILE." >&2; exit 1; }
test -f "$CONFIG_FILE" || { echo "FAIL: $CONFIG_FILE does not exist." >&2; exit 1; }
set -a
# shellcheck source=/dev/null
. "$CONFIG_FILE"
set +a

: "${HEAD_HOST:?missing HEAD_HOST}"
: "${WORKER_HOST:?missing WORKER_HOST}"
: "${HEAD_CLUSTER_IP:?missing HEAD_CLUSTER_IP}"
: "${CLUSTER_INTERFACE:?missing CLUSTER_INTERFACE}"
: "${MODEL_ROOT:?missing MODEL_ROOT}"
: "${VLLM_CACHE_ROOT:?missing VLLM_CACHE_ROOT}"
: "${VLLM_ENV_FILE:?missing VLLM_ENV_FILE}"

ROLE="${ROLE:-}"
case "$ROLE" in
  head) expected_host="$HEAD_HOST"; rank=0; headless=() ;;
  worker) expected_host="$WORKER_HOST"; rank=1; headless=(--headless) ;;
  *) echo "FAIL: ROLE must be head or worker." >&2; exit 1 ;;
esac

actual_host="$(hostname -s)"
test "$actual_host" = "$expected_host" || {
  echo "FAIL: ROLE=$ROLE requires $expected_host, but this host is $actual_host." >&2
  exit 1
}

self_ip="$(ip -4 -br addr show "$CLUSTER_INTERFACE" 2>/dev/null | awk '{print $3}' | cut -d/ -f1)"
test -n "$self_ip" || { echo "FAIL: no IPv4 address on $CLUSTER_INTERFACE." >&2; exit 1; }

model_dir="$MODEL_ROOT/DeepSeek-V4-Flash-0731"
test -d "$model_dir" || { echo "FAIL: $model_dir is missing." >&2; exit 1; }
test -f "$VLLM_ENV_FILE" || { echo "FAIL: $VLLM_ENV_FILE is missing." >&2; exit 1; }

IMAGE="eugr/spark-vllm-b12x@sha256:62749cdc94f9bbe92b028d4f6607d838cf690f0ac8c862cd159000a6dc1fb2b3"
container="gb10-deepseek-$ROLE"
max_len="${MAX_MODEL_LEN:-262144}"
gpu_util="${GPU_UTIL:-0.88}"
api_port="${API_PORT:-8000}"

spec_args=()
if [ "${NO_SPEC:-0}" != "1" ]; then
  spec_args=(--speculative-config "{\"method\":\"dspark\",\"num_speculative_tokens\":${SPEC_K:-5},\"draft_sample_method\":\"greedy\",\"attention_backend\":\"B12X_MLA_SPARSE\"}")
fi

docker rm -f "$container" >/dev/null 2>&1 || true
docker run --detach \
  --name "$container" \
  --restart unless-stopped \
  --network host \
  --ipc host \
  --gpus all \
  --cap-add IPC_LOCK \
  --device /dev/infiniband \
  --env-file "$VLLM_ENV_FILE" \
  --env "VLLM_HOST_IP=$self_ip" \
  --volume "$MODEL_ROOT:/models:ro" \
  --volume "$VLLM_CACHE_ROOT:/root/.cache/vllm" \
  --pull never \
  "$IMAGE" \
  vllm serve /models/DeepSeek-V4-Flash-0731 \
  --served-model-name deepseek-v4-flash-0731 \
  --port "$api_port" \
  --trust-remote-code \
  --kv-cache-dtype "${KV_DTYPE:-fp8}" \
  --block-size 256 \
  --max-model-len "$max_len" \
  --max-num-seqs 8 \
  --max-num-batched-tokens 8192 \
  --gpu-memory-utilization "$gpu_util" \
  --enable-prefix-caching \
  --default-chat-template-kwargs.thinking=false \
  --load-format instanttensor \
  --max-cudagraph-capture-size 64 \
  --compilation-config '{"cudagraph_mode":"FULL_AND_PIECEWISE","custom_ops":["all"]}' \
  --tensor-parallel-size 2 \
  --nnodes 2 \
  --moe-backend b12x \
  --linear-backend b12x \
  --attention-backend B12X_MLA_SPARSE \
  --tokenizer-mode deepseek_v4 \
  --tool-call-parser deepseek_v4 \
  --enable-auto-tool-choice \
  --reasoning-parser deepseek_v4 \
  --reasoning-config '{"reasoning_parser":"deepseek_v4","reasoning_start_str":"","reasoning_end_str":""}' \
  --node-rank "$rank" \
  --master-addr "$HEAD_CLUSTER_IP" \
  "${headless[@]}" \
  "${spec_args[@]}"

if [ "$ROLE" = head ]; then
  echo "Head started. Verify the API on port $api_port."
else
  echo "Worker started. Start the head next."
fi
