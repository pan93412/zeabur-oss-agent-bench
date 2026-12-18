#!/usr/bin/env bash
# Runs one agent on the tasks under one condition, k trials each, into results/<date>/.
#
#   scripts/run.sh <condition A|B> <agent: claude-code|codex|oracle|nop> [model] [k] [task dir]
#
# Credentials come from the environment only: ANTHROPIC_API_KEY or CLAUDE_CODE_OAUTH_TOKEN for
# claude-code, OPENAI_API_KEY (or CODEX_AUTH_JSON_PATH, a Codex auth.json) for codex.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
condition=${1:?condition A or B}
agent=${2:?agent}
model=${3:-}
k=${4:-5}
tasks=${5:-$root/tasks}
day=$(date -u +%Y-%m-%d)
name="$agent${model:+-${model//\//-}}-$condition"

export BENCH_ROOT=$root BENCH_CONDITION=$condition
args=(run -p "$tasks" -a "$agent" -k "$k" -n "${BENCH_CONCURRENCY:-3}" -y
  -o "$root/results/$day" --job-name "$name")
[[ -n $model ]] && args+=(-m "$model")
case $agent in
claude-code | codex) args+=(--resume-trajectory) ;;
esac
case $agent in
claude-code) args+=(--ak version=2.1.352) ;;
codex)
  args+=(--ak version=0.179.0)
  ;;
esac
exec harbor "${args[@]}"
