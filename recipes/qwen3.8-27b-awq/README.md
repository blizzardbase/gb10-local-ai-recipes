# Qwen3.8 27B AWQ INT4

## Tested components

Target model:

`cyankiwi/Qwen3.8-27B-AWQ-INT4`

Target revision:

`63768c10df38c0395e12ef49edac1bd539eaeeea`

DSpark drafter:

`RadixArk/Qwen3.8-27B-DSpark`

Drafter revision:

`923ed3a8572615643f0137e424e4ce4edd7f1cda`

Container image:

`eugr/spark-vllm-b12x@sha256:62749cdc94f9bbe92b028d4f6607d838cf690f0ac8c862cd159000a6dc1fb2b3`

## Prepare both nodes

1. Install Docker with NVIDIA GPU support.
2. Install the Hugging Face `hf` command.
3. Create the same model and cache directories on both nodes.
4. Copy `config/cluster.env.example` to a private file on each node.
5. Run `download-model.sh` on both nodes.
6. Run `download-drafter.sh` on both nodes.
7. Place the pinned container image on both nodes.

## Start

Run this on the worker first:

```bash
ROLE=worker CONFIG_FILE=/path/to/cluster.env bash launch.sh
```

Run this on the head second:

```bash
ROLE=head CONFIG_FILE=/path/to/cluster.env bash launch.sh
```

The worker command waits for the head. This is expected.

## Defaults

1. Context window: 262,144 tokens.
2. Tensor parallel size: two.
3. Maximum sequences: eight.
4. DSpark draft length: seven.
5. GPU memory use: 0.85.
6. Tool parser: `qwen3_xml`.
7. Thinking: off.

## Rollback

Set `NO_SPEC=1` on both nodes to remove the drafter from the comparison.

Set `MAX_MODEL_LEN=131072` on both nodes if the full context launch cannot allocate enough memory.

Never change both variables in one test.

## Acceptance

Run every check in [the verification guide](../../verify/README.md).

The endpoint is not accepted until a person reads several hundred generated tokens from each content class.
