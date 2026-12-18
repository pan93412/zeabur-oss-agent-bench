#!/bin/bash
set -euo pipefail
kubectl -n shop set env deploy/api LISTEN_PORT-
kubectl -n shop rollout status deploy/api --timeout=300s
echo "api is running again."
