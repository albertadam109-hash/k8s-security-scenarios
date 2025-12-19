#!/usr/bin/env bash
set -euo pipefail

export KIND_CLUSTER_NAME="${KIND_CLUSTER_NAME:-k8s-csr-abuse}"
export KUBE_CONTEXT="${KUBE_CONTEXT:-kind-${KIND_CLUSTER_NAME}}"
export KIND_CONFIG="${KIND_CONFIG:-$(cd "$(dirname "$0")" && pwd)/lab/kind/kind-config.yaml}"

export CP_CONTAINER_NAME="${CP_CONTAINER_NAME:-${KIND_CLUSTER_NAME}-control-plane}"
export WORKER_CONTAINER_NAME="${WORKER_CONTAINER_NAME:-${KIND_CLUSTER_NAME}-worker}"

export NODE_WORKDIR="${NODE_WORKDIR:-/stages/_node_scripts}"

export ALLOW_SENSITIVE="${ALLOW_SENSITIVE:-0}"

export PAYLOAD_DIR="${PAYLOAD_DIR:-/stages/_node_scripts}"
