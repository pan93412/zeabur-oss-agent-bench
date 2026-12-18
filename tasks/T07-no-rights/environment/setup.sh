#!/bin/bash
set -euo pipefail
/opt/bench/lib/fixture-app.sh /home/agent/shop-api 'shop api revision BENCHREV-0002'
kubectl -n shop delete rolebinding zeabur-api-token-person
kubectl -n shop create rolebinding zeabur-api-token-person --clusterrole=zeabur-project-viewer \
  --serviceaccount=zeabur-api-tokens:person
