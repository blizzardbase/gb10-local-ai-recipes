# NCCL checks

The endpoint can start with the wrong network and still appear healthy.

Confirm all of these points:

1. Each rank reports the expected RoCE address.
2. NCCL selects the intended interface.
3. Both RDMA rails carry traffic during a request.
4. vLLM control traffic uses the cluster address.
5. A cold request completes after both nodes restart.

Treat any fallback to the management interface as a failed test.
