# Correctness before speed

A fast model can still be unusable.

One DeepSeek configuration reached strong speed while inserting unrelated characters and broken fragments into otherwise correct text. Short checks often passed because corruption increased with output length.

The acceptance rule is simple:

1. Generate several hundred tokens.
2. Test prose, code, structured output, and tool calls separately.
3. Save and read the complete outputs.
4. Reject the configuration if any content class fails.

A speed number proves only speed.
