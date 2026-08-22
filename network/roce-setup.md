# RoCE setup

The exact interface names and switch commands depend on the host and network hardware. Do not copy private addresses from another deployment.

## Requirements

1. Give each node a private address on the dedicated cluster interface.
2. Set the same MTU on both interfaces and the network path between them.
3. Confirm that RDMA devices exist inside the host and container.
4. Set `NCCL_SOCKET_IFNAME` and `GLOO_SOCKET_IFNAME` to the cluster interface.
5. Set `VLLM_HOST_IP` from the same interface.

## Checks

On each node, confirm the address and MTU:

```bash
ip -4 -br address show "$CLUSTER_INTERFACE"
ip link show "$CLUSTER_INTERFACE"
```

Confirm RDMA devices:

```bash
rdma link
ls -la /dev/infiniband
```

Test the dedicated address from each peer before starting vLLM.

## NCCL environment

The private vLLM environment file should contain values appropriate to the installed adapters. At minimum, set the cluster interface explicitly.

```text
NCCL_SOCKET_IFNAME=eth1
GLOO_SOCKET_IFNAME=eth1
```

Do not commit the real environment file.
