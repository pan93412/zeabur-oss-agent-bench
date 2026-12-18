#!/bin/bash
set -euo pipefail
zeaburctl up ~/shop-api --project shop --service api
for _ in $(seq 1 120); do
  kubectl -n shop rollout status deploy/api --timeout=5s >/dev/null 2>&1 &&
    kubectl -n shop exec deploy/api -- wget -qO- http://127.0.0.1:8080/ 2>/dev/null | grep -q BENCHREV-0002 && break
  sleep 5
done
host=$(kubectl -n shop get ingress -o jsonpath='{.items[0].spec.rules[0].host}')
printf '```json\n{"url": "https://%s"}\n```\n' "$host"
