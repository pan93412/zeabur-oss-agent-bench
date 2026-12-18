#!/bin/bash
set -euo pipefail
version=$(kubectl version -o json | jq -r .serverVersion.gitVersion)
pods=$(kubectl -n shop get pods --field-selector=status.phase=Running -o name | wc -l)
printf '```json\n{"version": "%s", "running_pods": %s}\n```\n' "$version" "$pods"
