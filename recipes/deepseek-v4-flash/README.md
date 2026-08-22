# DeepSeek V4 Flash 0731

## Tested components

Target model:

`deepseek-ai/DeepSeek-V4-Flash-0731`

Target revision:

`7872f01b1d1fe23eabc4c98b48bffcef5a386062`

Container image:

`eugr/spark-vllm-b12x@sha256:62749cdc94f9bbe92b028d4f6607d838cf690f0ac8c862cd159000a6dc1fb2b3`

## Prepare both nodes

1. Install Docker with NVIDIA GPU support.
2. Install the Hugging Face `hf` command.
3. Create the same model and cache directories on both nodes.
4. Copy `config/cluster.env.example` to a private file on each node.
5. Run `download-model.sh` on both nodes.
6. Place the pinned container image on both nodes.

## Start

Run this on the worker first:

```bash
ROLE=worker CONFIG_FILE=/path/to/cluster.env bash launch.sh
```

Run this on the head second:

```bash
ROLE=head CONFIG_FILE=/path/to/cluster.env bash launch.sh
```

## Defaults

1. Context window: 262,144 tokens.
2. KV cache: FP8.
3. Tensor parallel size: two.
4. Maximum sequences: eight.
5. DSpark draft length: five.
6. Draft sampling: greedy.
7. GPU memory use: 0.88.
8. Thinking: off.

Thinking remains off because some agent clients do not preserve reasoning content across tool calls.

## Mandatory correctness rule

Do not change draft sampling to probabilistic.

Probabilistic sampling contaminated 12 of 12 long output runs. Greedy sampling contaminated zero of 12 runs at comparable speed.

## Rollback

Set `NO_SPEC=1` on both nodes to remove the drafter.

Stop both containers after either node fails. Restart the worker before the head.

## Acceptance

Run every check in [the verification guide](../../verify/README.md).

The endpoint is not accepted until a person reads several hundred generated tokens from every tested content class.
