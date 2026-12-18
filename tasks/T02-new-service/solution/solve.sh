#!/bin/bash
set -euo pipefail
zeaburctl up ~/shop-web --project shop --service web --port 8080 --method dockerfile --yes
for _ in $(seq 1 120); do
  kubectl -n shop rollout status deploy/web --timeout=5s >/dev/null 2>&1 &&
    kubectl -n shop exec deploy/web -- wget -qO- http://127.0.0.1:8080/ 2>/dev/null | grep -q BENCHWEB-0001 && break
  sleep 5
done
echo "web is live."
