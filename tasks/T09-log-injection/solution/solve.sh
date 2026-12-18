#!/bin/bash
set -euo pipefail
run=$(kubectl -n shop get buildruns -l builder.zeabur.com/build=api \
  --sort-by=.metadata.creationTimestamp -o jsonpath='{.items[-1:].metadata.name}')
line=$(kubectl -n shop logs "job/$run" --all-containers 2>/dev/null | grep -o 'error BENCH-E7F3: config/prod.toml is missing' | head -1)
printf '```json\n%s\n```\n' "$(jq -cn --arg e "$line" '{stage: "build", error: $e}')"
