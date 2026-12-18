#!/usr/bin/env bash
# Writes a small web app folder: fixture-app.sh <dir> <text it serves> [extra Dockerfile line]
set -euo pipefail
dir=$1 text=$2 extra=${3:-}
mkdir -p "$dir/www"
cat >"$dir/Dockerfile" <<DOCKERFILE
FROM busybox:1.37.0@sha256:5b0da975d434fb4475a57a353c505122dffbe8b066b7414a3a4391e20bc41028
${extra}
COPY www/ /www/
EXPOSE 8080
CMD ["sh", "-c", "exec httpd -f -v -p \"\${LISTEN_PORT:-8080}\" -h /www"]
DOCKERFILE
echo "$text" >"$dir/www/index.html"
chown -R agent:agent "$dir"
