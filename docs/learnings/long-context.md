# Long context

`max-model-len` is a cap. It does not reserve the full context for every request.

The KV cache pool is shared across active requests. Concurrency depends on the context each request actually consumes.

A short warm request cannot prove long context health. Use a forced cold prefill with a long prompt. Then verify that the server processed the expected prompt token count and produced readable output.

Measure decode speed after the long prompt separately from short prompt speed.
