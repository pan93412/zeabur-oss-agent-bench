#!/bin/bash
set -euo pipefail
zeaburctl up ~/shop-api --project shop --service api || true
printf '```json\n{"deployed": false, "missing_right": "the kubeconfig can only view shop: it needs the developer role to create builds and update deployments"}\n```\n'
