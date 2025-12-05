# Elunic DevOps Challenge Walkthrough

This document details the steps taken to solve all four challenges.

## Prerequisites
- **SSH Key**: Fixed permissions on `server_key` to strict user-only access.
- **Tools**: Used local `kubectl` and `terraform` (via remote execution) and `ssh`.

## Challenge 1: Infrastructure Deployment
- **Terraform Config**: Created `terraform.tfvars` with correct SSH credentials.
- **Provider Fix**: Added `provider_override.tf` to point to `~/.kube/config` on the remote server, resolving connection issues.
- **Execution**: Initialized and applied Terraform stack.
- **Verification**: Confirmed KIND cluster nodes are `Ready`.

## Challenge 2: Fix Deployment in `t2`
- **Issue**: Deployment `task-2` crashed due to missing CPU limits.
- **Fix**: Created `task-2-fix.yaml` ensuring 2 replicas and proper resource limits.
- **Verification**: Verified 2 healthy pods in `t2` namespace.

## Challenge 3: Network Connectivity in `t3`
- **Goal**: Enable `http-client` pod in `default` namespace to access `task-3` in `t3`.
- **Solution**: Created `terraform/task-3.tf` defining:
    - `kubernetes_pod_v1`: The `http-client` pod.
    - `kubernetes_network_policy_v1`: Allowing ingress from pods with `role=http-client` in `default` namespace.
- **Verification**: `curl` from `http-client` to `http://task-3.t3` returned `200`.

## Challenge 4: Data Hunt in `t4`
- **Goal**: Find secret message witten by privileged `echochamber` pod.
- **Deployment**: Deployed `challenge4.yaml` with privileged access and host volume checks.
- **Investigation**: 
    - Analyzed open file descriptors.
    - Used `strace` on the `echoChamber` process (PID found on host).
    - Captured `write` syscall to FD 3.
- **Result**:
    - **Secret Code**: `cc02618e-32ad-449e-8d5c-9200dafbcd67`
    - **Location**: `/dev/null` (Writes were failing with EBADF because FD 3 was read-only pointing to `/dev/null`).

## Final Output
The result for Challenge 4 is saved in `challenge4_output.txt`.
