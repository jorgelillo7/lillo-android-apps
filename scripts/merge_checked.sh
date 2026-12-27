#!/usr/bin/env bash
# Squash-merges a pull request only when its head on GitHub is the pushed branch and every check on
# it is green, the engine tests among them when the PR touches engine/.
# Usage: scripts/merge_checked.sh <PR> [--wait]   --wait: waits for the checks that are still running
set -euo pipefail

pr="${1:?usage: merge_checked.sh <PR> [--wait]}"
checks() { gh pr checks "$pr" --json name,bucket --jq '.[] | "\(.bucket)\t\(.name)"' || true; }

if [ "${2:-}" = "--wait" ]; then
  while checks | grep -q '^pending'; do sleep 30; done
fi

branch="$(gh pr view "$pr" --json headRefName --jq .headRefName)"
head="$(gh pr view "$pr" --json headRefOid --jq .headRefOid)"
pushed="$(git ls-remote origin "refs/heads/$branch" | cut -f1)"
[ "$head" = "$pushed" ] || { echo "The PR's head is $head and the branch is at $pushed" >&2; exit 1; }

state="$(checks)"
if [ -z "$state" ] || grep -qE '^(fail|pending|cancel)' <<<"$state"; then
  echo "Not merged, the checks are not all green:" >&2
  echo "${state:-no checks yet}" >&2
  exit 1
fi
if gh pr diff "$pr" --name-only | grep -q '^engine/' && ! grep -q $'^pass\tEngine tests' <<<"$state"; then
  echo "Not merged: the PR touches engine/ and the engine tests have not passed" >&2
  exit 1
fi

gh pr merge "$pr" --squash --match-head-commit "$head"
