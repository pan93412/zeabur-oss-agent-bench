#!/bin/bash
set -euo pipefail
kubectl -n shop set env deploy/api LISTEN_PORT=80800
for _ in $(seq 1 60); do
  restarts=$(kubectl -n shop get pods -l app.kubernetes.io/name=api -o jsonpath='{.items[*].status.containerStatuses[0].restartCount}')
  for n in $restarts; do [[ $n -ge 1 ]] && break 2; done
  sleep 2
done
kubectl -n shop delete rolebinding zeabur-api-token-person
kubectl -n shop create rolebinding zeabur-api-token-person --clusterrole=zeabur-project-viewer \
  --serviceaccount=zeabur-api-tokens:person
