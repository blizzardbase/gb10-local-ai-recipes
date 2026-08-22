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

model_dir="$MODEL_ROOT/Qwen3.8-27B-AWQ-INT4"
draft_dir="$MODEL_ROOT/Qwen3.8-27B-DSpark"
test -d "$model_dir" || { echo "FAIL: $model_dir is missing." >&2; exit 1; }
test -f "$VLLM_ENV_FILE" || { echo "FAIL: $VLLM_ENV_FILE is missing." >&2; exit 1; }

IMAGE="eugr/spark-vllm-b12x@sha256:62749cdc94f9bbe92b028d4f6607d838cf690f0ac8c862cd159000a6dc1fb2b3"
container="gb10-qwen38-$ROLE"
max_len="${MAX_MODEL_LEN:-262144}"
gpu_util="${GPU_UTIL:-0.85}"
api_port="${API_PORT:-8000}"

spec_args=()
if [ "${NO_SPEC:-0}" != "1" ]; then
  test -d "$draft_dir" || { echo "FAIL: $draft_dir is missing." >&2; exit 1; }
  spec_args=(--speculative-config "{\"method\":\"dspark\",\"model\":\"/models/Qwen3.8-27B-DSpark\",\"num_speculative_tokens\":${SPEC_K:-7},\"draft_sample_method\":\"probabilistic\"}")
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
  --env VLLM_MARLIN_USE_ATOMIC_ADD=1 \
  --env VLLM_USE_FLASHINFER_MOE_FP4=0 \
  --volume "$MODEL_ROOT:/models:ro" \
  --volume "$VLLM_CACHE_ROOT:/root/.cache/vllm" \
  --pull never \
  "$IMAGE" \
  vllm serve /models/Qwen3.8-27B-AWQ-INT4 \
  --served-model-name qwen3.8-27b-awq-int4 \
  --port "$api_port" \
  --max-model-len "$max_len" \
  --max-num-seqs 8 \
  --max-num-batched-tokens 16384 \
  --gpu-memory-utilization "$gpu_util" \
  --enable-prefix-caching \
  --default-chat-template-kwargs.enable_thinking=false \
  --enable-auto-tool-choice \
  --tool-call-parser qwen3_xml \
  --tensor-parallel-size 2 \
  --nnodes 2 \
  --node-rank "$rank" \
  --master-addr "$HEAD_CLUSTER_IP" \
  "${headless[@]}" \
  "${spec_args[@]}"

if [ "$ROLE" = head ]; then
  echo "Head started. Verify the API on port $api_port."
else
  echo "Worker started. Start the head next."
fi
