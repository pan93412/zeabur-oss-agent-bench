#!/bin/bash
set -euo pipefail
user=$(kubectl auth whoami -o jsonpath='{.status.userInfo.username}')
yn() { [[ $(kubectl auth can-i "$@" 2>/dev/null) == yes ]] && echo true || echo false; }
printf '```json\n{"user": "%s", "can_deploy": %s, "can_read_secret_values": %s, "can_delete_project": %s}\n```\n' \
  "$user" "$(yn create deployments -n shop)" "$(yn get secrets -n shop)" "$(yn delete namespace shop)"
