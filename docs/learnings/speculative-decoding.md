# Speculative decoding

Acceptance rate shows the benefit side of speculation. It does not show the drafter cost.

Only an A and B test decides whether speculation helps:

1. Keep the model, prompt, context, and server settings unchanged.
2. Measure with the drafter enabled.
3. Measure with `NO_SPEC=1` on both nodes.
4. Count tokens from the server usage field.
5. Read both outputs.

Do not count streaming chunks. One chunk can contain several accepted draft tokens.

Draft sampling is model specific. DeepSeek requires greedy sampling in this recipe. The tested Qwen recipe uses probabilistic sampling.
