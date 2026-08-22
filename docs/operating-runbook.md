# Operating runbook

## Start

1. Confirm the worker and head have the same model revision.
2. Confirm the pinned container image exists on both nodes.
3. Confirm the RoCE interface on both nodes.
4. Start the worker.
5. Start the head.
6. Run the endpoint and correctness checks.

## Stop

Stop the head first. Then stop the worker.

## Recover

After any crash, stop both containers. Start the worker and then the head.

## Change a setting

Change one variable. Restart both nodes. Run the same verification inputs. Compare the server usage and saved outputs.
