# Troubleshooting

## The worker waits without an endpoint

This is normal before the head starts.

## The head waits forever

Stop both containers. A zombie peer can remain after one node crashes. Start the worker and the head again.

## The pair uses the wrong network

Check `VLLM_HOST_IP`, `NCCL_SOCKET_IFNAME`, and `GLOO_SOCKET_IFNAME`. All must identify the dedicated cluster interface.

## Speed looks too low

Confirm that the count comes from `completion_tokens`. Streaming chunks are not token counts.

Compare one content class at a time. Prose, code, counting, and structured output can differ sharply.

## Output becomes corrupt

Save the complete response. Disable speculation on both nodes. Repeat the same prompt. For DeepSeek, confirm that draft sampling remains greedy.

## The full context launch fails

Reduce `MAX_MODEL_LEN` to 131072 on both nodes. Do not raise GPU memory use without measuring restart reliability.
