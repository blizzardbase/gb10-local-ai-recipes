# Architecture

The cluster has one head node and one worker node.

Each node stores the complete target checkpoint. vLLM divides each inference request across both GPUs with tensor parallel size two.

The management network carries administration traffic. A separate RoCE interface carries NCCL and vLLM control traffic.

The worker starts first and waits for the head. The head starts second and exposes the API.

If either process crashes, stop both processes. Then start the worker and the head again. A surviving process can become a zombie peer that waits for a process group that no longer exists.
