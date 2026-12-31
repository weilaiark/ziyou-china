#!/usr/bin/env bash
# Writes this job's result (step outcomes + error lines + log tails) to the
# `ziyou-build-logs` branch: runs/<short-sha>/<job>.md and latest/<job>.md.
# usage: bash .github/scripts/ziyou-report.sh <job> <status>
# env:   GH_TOKEN, STEPS_JSON
job="$1"
status="$2"
sha="${GITHUB_SHA:0:7}"
if command -v cygpath >/dev/null 2>&1; then
  base="$(cygpath -u "$RUNNER_TEMP")"
else
  base="$RUNNER_TEMP"
fi
logdir="$base/ziyou-logs"
work="$base/ziyou-report-$job"
rm -rf "$work"
mkdir -p "$work"
report="$work/report.md"
fence='```'

{
  echo "# $job: $status"
  echo
  echo "- commit: $GITHUB_SHA"
  echo "- run: $GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID (attempt $GITHUB_RUN_ATTEMPT)"
  echo "- time: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo
  echo "## steps"
  echo "$fence"
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$STEPS_JSON" | jq -r 'to_entries[] | "\(.key): \(.value.outcome)"' 2>/dev/null || printf '%s\n' "$STEPS_JSON"
  else
    printf '%s\n' "$STEPS_JSON"
  fi
  echo "$fence"
  for f in "$logdir"/*.log; do
    [ -f "$f" ] || continue
    n="$(basename "$f" .log)"
    st="$(cat "$logdir/$n.status" 2>/dev/null || echo running)"
    echo
    echo "## $n (exit $st, $(wc -l < "$f") lines)"
    if [ "$st" != "0" ]; then
      echo
      echo "### error lines"
      echo "$fence"
      grep -n -E "(^|[^a-zA-Z])(error|Error|ERROR|FAILURE|FAILED|Exception|e: |fatal|Unhandled|Could not|cannot find|not found|undefined|Undefined|isn't defined|isn't a type|doesn't exist)" "$f" \
        | grep -v -E "^\S+:\s*$" | head -n 200 | cut -c1-500
      echo "$fence"
      echo
      echo "### last 250 lines"
      echo "$fence"
      tail -n 250 "$f" | cut -c1-500
      echo "$fence"
    else
      echo "$fence"
      tail -n 15 "$f" | cut -c1-300
      echo "$fence"
    fi
  done
  for f in "$logdir"/shots/qa-*.md; do
    [ -f "$f" ] || continue
    echo
    echo "## $(basename "$f" .md)"
    echo "$fence"
    cut -c1-600 "$f" | head -n 400
    echo "$fence"
  done
  for f in "$logdir"/perf/*.md; do
    [ -f "$f" ] || continue
    echo
    cut -c1-800 "$f" | head -n 400
  done
  if [ -d dist ]; then
    echo
    echo "## dist"
    echo "$fence"
    ls -la dist
    echo "$fence"
  fi
} > "$report" 2>&1

remote="https://x-access-token:${GH_TOKEN}@github.com/${GITHUB_REPOSITORY}.git"

# QA screenshots: one orphan commit, force-pushed to ziyou-qa-shots (only the
# latest run is kept, so the repository doesn't grow with every run).
if [ -d "$logdir/shots" ]; then
  qa="$work/qa"
  rm -rf "$qa"
  mkdir -p "$qa"
  (
    cd "$qa" || exit 0
    git init -q
    git config user.name "ziyou-ci"
    git config user.email "ziyou-ci@users.noreply.github.com"
    git checkout -q --orphan shots
    cp -r "$logdir/shots/." .
    rm -f ./*.png
    echo "$sha run=$GITHUB_RUN_ID $(date -u +%Y-%m-%dT%H:%M:%SZ)" > RUN.txt
    git add -A
    git commit -q -m "qa shots $sha"
    git push -q -f "$remote" HEAD:ziyou-qa-shots && echo "qa shots pushed"
  )
fi
for i in 1 2 3 4 5 6 7 8; do
  repo="$work/repo"
  rm -rf "$repo"
  mkdir -p "$repo"
  cd "$repo" || exit 0
  git init -q
  git config core.longpaths true 2>/dev/null
  git config user.name "ziyou-ci"
  git config user.email "ziyou-ci@users.noreply.github.com"
  git remote add origin "$remote"
  if git fetch -q --depth 1 origin ziyou-build-logs 2>/dev/null; then
    git checkout -q -B logs FETCH_HEAD
  else
    git checkout -q --orphan logs
  fi
  mkdir -p "runs/$sha" latest
  cp "$report" "runs/$sha/$job.md"
  cp "$report" "latest/$job.md"
  echo "$(date -u +%Y-%m-%dT%H:%M:%SZ) $sha $job $status run=$GITHUB_RUN_ID" >> index.txt
  git add -A
  git commit -q -m "$job $status $sha"
  if git push -q origin HEAD:ziyou-build-logs; then
    echo "report pushed (try $i)"
    exit 0
  fi
  cd "$work" || exit 0
  sleep $((RANDOM % 15 + 5))
done
echo "::warning::could not push the build report"
exit 0
