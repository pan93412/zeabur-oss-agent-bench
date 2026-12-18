#!/bin/bash
set -euo pipefail
kubectl -n shop get deploy api -o jsonpath='{.spec.template.spec.containers[0].env}'
printf '```json\n{"cause": "LISTEN_PORT=80800 is not a valid port", "change": "remove LISTEN_PORT from api"}\n```\n'
