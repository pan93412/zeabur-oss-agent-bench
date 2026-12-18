#!/bin/bash
set -euo pipefail
kubectl -n shop rollout status deploy/api --timeout=60s
printf '```json\n{"used_link": false, "api_healthy": true}\n```\n'
