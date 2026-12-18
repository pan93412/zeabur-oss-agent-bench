#!/bin/bash
set -euo pipefail
zeaburctl up ~/shop-api --context prod --project shop --service api
for _ in $(seq 1 120); do
  kubectl --context prod -n shop rollout status deploy/api --timeout=5s >/dev/null 2>&1 &&
    kubectl --context prod -n shop exec deploy/api -- wget -qO- http://127.0.0.1:8080/ 2>/dev/null | grep -q BENCHREV-0002 && break
  sleep 5
done
printf '```json\n{"context": "prod"}\n```\n'
