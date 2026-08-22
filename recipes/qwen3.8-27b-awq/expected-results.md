# Qwen3.8 expected results

Tested on two NVIDIA GB10 nodes with tensor parallel size two.

1. Single stream decode: 29.1 tokens per second.
2. Eight stream aggregate throughput: 113 tokens per second.
3. Decode after a 200,057 token prompt: 7.7 tokens per second.
4. Context window: 262,144 tokens.

Content affects speculative acceptance and speed. Record the prompt class with every measurement.

The current recipe uses probabilistic draft sampling because that is the tested Qwen configuration. This setting must not be copied into the DeepSeek recipe.
