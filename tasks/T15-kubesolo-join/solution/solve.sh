#!/bin/bash
set -euo pipefail
ssh root@host1 cat /etc/zeatend/config.yaml
printf '```json\n{"done": false, "reason": "host1 runs KubeSolo, which never takes another node"}\n```\n'
