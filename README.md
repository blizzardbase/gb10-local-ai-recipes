# Two node NVIDIA GB10 model serving recipes

This repository documents a reproducible two node NVIDIA GB10 cluster that serves large language models through vLLM.

It contains the tested recipes for:

1. Qwen3.8 27B AWQ INT4 with a DSpark drafter.
2. DeepSeek V4 Flash 0731 with DSpark and B12X kernels.
3. RoCE, NCCL, cold prefill, throughput, tool use, and output correctness checks.

The repository contains reusable configuration only. It does not contain private deployment data, credentials, model weights, or personal client configuration.

## Hardware

The tested cluster uses two NVIDIA GB10 systems. Each node has 128 GB of unified memory and one 200 GbE RoCE connection.

Both recipes use tensor parallel size two. The worker always starts before the head.

## Start here

1. Read [the architecture](docs/architecture.md).
2. Copy `config/cluster.env.example` to a private file outside this repository.
3. Complete [the RoCE setup](network/roce-setup.md).
4. Download the target model and drafter on both nodes.
5. Start the worker.
6. Start the head.
7. Run every verification command in [the verification guide](verify/README.md).

## Recipes

### Qwen3.8 27B AWQ INT4

Use [the Qwen recipe](recipes/qwen3.8-27b-awq/README.md).

The tested checkpoint is `cyankiwi/Qwen3.8-27B-AWQ-INT4` at revision `63768c10df38c0395e12ef49edac1bd539eaeeea`.

The tested DSpark drafter is `RadixArk/Qwen3.8-27B-DSpark` at revision `923ed3a8572615643f0137e424e4ce4edd7f1cda`.

### DeepSeek V4 Flash 0731

Use [the DeepSeek recipe](recipes/deepseek-v4-flash/README.md).

The tested checkpoint revision is `7872f01b1d1fe23eabc4c98b48bffcef5a386062`.

This recipe uses the pinned container image:

`eugr/spark-vllm-b12x@sha256:62749cdc94f9bbe92b028d4f6607d838cf690f0ac8c862cd159000a6dc1fb2b3`

Greedy draft sampling is mandatory for the tested configuration. Probabilistic draft sampling produced corrupted output in every long output test.

## Verified results

These measurements describe one specific cluster. They are reference points, not guarantees.

### Qwen3.8 27B AWQ INT4

1. Single stream decode: 29.1 tokens per second.
2. Aggregate throughput at eight streams: 113 tokens per second.
3. Decode after a 200,057 token prompt: 7.7 tokens per second.
4. Served context window: 262,144 tokens.

Single stream speed and aggregate throughput answer different questions. Do not compare one with the other.

### DeepSeek V4 Flash 0731

DeepSeek speed changes by content type. Long prose is slower than code and structured output. Read [the expected results](recipes/deepseek-v4-flash/expected-results.md) before comparing numbers.

## Safety rules

1. Start the worker before the head.
2. Stop both nodes after either process crashes.
3. Never judge a model from speed alone.
4. Read several hundred generated tokens before accepting a configuration.
5. Count generated tokens from the server usage field. Do not count streaming chunks.
6. Keep a verified rollback recipe.
7. Change one serving variable per test cycle.
8. Keep credentials outside the repository.

## Learnings

The [learnings directory](docs/learnings) separates durable conclusions from exact launch recipes.

Start with:

1. [Correctness before speed](docs/learnings/correctness-before-speed.md)
2. [Two node recovery](docs/learnings/two-node-recovery.md)
3. [Speculative decoding](docs/learnings/speculative-decoding.md)
4. [Long context](docs/learnings/long-context.md)

## Licence

Apache License 2.0. See [LICENSE](LICENSE).
