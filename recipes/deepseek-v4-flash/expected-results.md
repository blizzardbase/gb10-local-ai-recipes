# DeepSeek expected results

Tested on two NVIDIA GB10 nodes with tensor parallel size two.

The same greedy DSpark configuration produced different speeds by content class:

1. Counting: 90.1 tokens per second.
2. Code: 73.2 tokens per second.
3. Structured output: 75.7 tokens per second.
4. Prose: 30.7 tokens per second.

Probabilistic draft sampling contaminated 12 of 12 runs. Greedy sampling contaminated zero of 12 runs.

These measurements came from server usage counts. They did not count streaming chunks.
