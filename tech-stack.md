# Technical stack

## Bash

Why this one: the recipes run directly on Linux hosts and remain easy to inspect.

Chosen over: Python orchestration, which would add a runtime and hide the exact container command.

## Docker

Why this one: the tested vLLM build ships as a pinned container image.

Chosen over: a host Python environment, which is harder to reproduce across both nodes.

## vLLM

Why this one: it supports two node tensor parallel serving, tool calls, long context, and speculative decoding.

Chosen over: TensorRT LLM, which would require a different build and tuning workflow.

## RoCE and NCCL

Why this one: the two GB10 nodes need a fast GPU communication path for every request.

Chosen over: the management network, which is too slow for tensor parallel serving.

## GitHub Actions

Why this one: it checks shell syntax, private patterns, and repository structure on every contribution.

Chosen over: manual checks alone, which cannot stop a private value from entering a future change.
