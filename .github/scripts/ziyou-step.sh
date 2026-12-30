#!/usr/bin/env bash
# Runs one build step, keeps its full output for the build report.
# usage: bash .github/scripts/ziyou-step.sh <name> -- <command...>
name="$1"
shift
[ "${1:-}" = "--" ] && shift
if command -v cygpath >/dev/null 2>&1; then
  base="$(cygpath -u "$RUNNER_TEMP")"
else
  base="$RUNNER_TEMP"
fi
dir="$base/ziyou-logs"
mkdir -p "$dir"
set -o pipefail
"$@" 2>&1 | tee "$dir/$name.log"
st=${PIPESTATUS[0]}
echo "$st" > "$dir/$name.status"
exit "$st"
