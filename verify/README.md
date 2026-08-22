# Verification guide

Run these checks after both nodes form the process group and the head exposes the API.

Set the endpoint and served model:

```bash
export ENDPOINT=http://127.0.0.1:8000
export MODEL=qwen3.8-27b-awq-int4
```

Use the private or authenticated address that applies to your deployment.

## Required checks

1. Run `bash verify/verify-endpoint.sh`.
2. Run `bash verify/throughput.sh`.
3. Run `bash verify/long-output.sh` for prose, code, and structured output.
4. Run a cold prefill with a long prompt that fits your available context.
5. Inspect the server token usage.
6. Read every saved output.
7. Repeat with tools attached if your clients use tools.

## Acceptance record

Record:

1. Hardware and network.
2. Model identifier and revision.
3. Image digest.
4. Context window.
5. Prompt and completion token counts.
6. Single stream speed.
7. Aggregate throughput.
8. Whether speculation was active.
9. Content class.
10. Human read result.

Never merge single stream and aggregate results into one number.
