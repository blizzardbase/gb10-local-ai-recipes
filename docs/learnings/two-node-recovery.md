# Two node recovery

Every request uses both nodes. NCCL, the worker, and the RoCE link are therefore on the critical path.

Start the worker before the head.

If either process crashes, stop both processes. A surviving process can wait forever for its previous peer. Then start the worker and the head again.

Set `VLLM_HOST_IP` from the RoCE interface. Otherwise vLLM can choose the slower management address while NCCL uses RoCE. The endpoint can work while the measurement silently includes the wrong control path.
