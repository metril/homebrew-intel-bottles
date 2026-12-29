#!/usr/bin/env bash
# Dispatch a fresh build when GitHub never assigned a runner to some job of run $1.
# Real build failures are not retried. Set DRY_RUN=1 to only print the decision.
set -euo pipefail
run_id=$1
repo=$GITHUB_REPOSITORY
max_failures=6   # per 12 hours, so a long runner shortage cannot loop forever

starved=0
for job in $(gh api --paginate "repos/$repo/actions/runs/$run_id/jobs?per_page=100" \
    -q '.jobs[] | select((.conclusion == "cancelled" or .conclusion == "failure") and (.runner_name // "") == "") | .id'); do
  n=$(gh api "repos/$repo/check-runs/$job/annotations" \
    -q '[.[] | select(.message | contains("not acquired by Runner"))] | length')
  if [ "$n" -gt 0 ]; then starved=$((starved + 1)); fi
done
echo "jobs that never got a runner: $starved"
if [ "$starved" -eq 0 ]; then exit 0; fi

failures=$(gh run list --repo "$repo" --workflow build.yml --status failure -L 50 --json createdAt \
  -q '[.[] | select((.createdAt | fromdate) > (now - 43200))] | length')
echo "failed runs in the last 12h: $failures"
if [ "$failures" -ge "$max_failures" ]; then
  echo "::warning::Runner shortage persists; leaving it to the daily schedule"
  exit 0
fi
if [ -n "${DRY_RUN:-}" ]; then echo "would dispatch"; exit 0; fi
gh workflow run build.yml --repo "$repo"
