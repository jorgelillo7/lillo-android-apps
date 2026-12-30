#!/usr/bin/env bash
# The two halves of an engine game's beta, around its pull request:
#   scripts/engine-beta.sh prepare engine/<game> <version>   on a branch, before the PR
#   scripts/engine-beta.sh publish engine/<game> <PR>        once the PR is ready to merge
#
# prepare: raises versionCode by one and sets the version name in export_presets.cfg and
#   project.godot (nothing is raised when the version is already set, so it can be run again), then
#   asks for the game's release-notes.md row, runs the checks and plays the smoke test on the
#   emulator, which it starts and stops. Commits nothing. Read the screenshots in
#   build/smoke-test/<game>/ and write the Play notes before opening the PR.
# publish: waits for the PR's checks and merges it (merge_checked.sh), uploads the bundle from
#   master to internal testing (engine-release.sh) and promotes it to open testing with its
#   listing. People outside the family get it: only with the owner's yes. Never production.
set -euo pipefail

usage="usage: engine-beta.sh prepare engine/<game> <version> | publish engine/<game> <PR>"
command="${1:?$usage}"
project="${2:?$usage}"
value="${3:?$usage}"
project="${project%/}"
game="$(basename "$project")"
cd "$(dirname "$0")/.."
presets="$project/export_presets.cfg"
[ -f "$presets" ] || { echo "$project has no export_presets.cfg" >&2; exit 1; }

prepare() {
  local version="$1" code
  [ "$(git branch --show-current)" != master ] || { echo "On master: make a branch first" >&2; exit 1; }
  [[ "$version" =~ ^[0-9]+(\.[0-9]+)+$ ]] || { echo "Not a version: $version" >&2; exit 1; }
  code="$(sed -n 's/^version\/code=//p' "$presets")"
  if ! grep -qxF "version/name=\"$version\"" "$presets"; then
    code=$((code + 1))
    sed -i '' -e "s|^version/code=.*|version/code=$code|" -e "s|^version/name=.*|version/name=\"$version\"|" "$presets"
    sed -i '' "s|^config/version=.*|config/version=\"$version\"|" "$project/project.godot"
  fi
  echo "$game $version, versionCode $code"
  grep -qF "| $code | $version |" "$project/release-notes.md" ||
    { echo "Add the row '| $code | $version | <date> | …' to $project/release-notes.md and run this again" >&2; exit 1; }

  local python=python3
  [ -x .venv/bin/python ] && python=.venv/bin/python
  for check in check_specs check_paid_assets check_app_links; do "$python" "scripts/$check.py"; done
  [ ! -f "$project/engine-profile.py" ] || "$python" scripts/engine_profile_check.py "$project"

  scripts/godot.sh --headless --path "$project" --import >/dev/null 2>&1 || true
  trap 'scripts/emulator.sh stop' EXIT
  scripts/emulator.sh start --headless
  "$project/tools/smoke_test.sh"
  echo "Read the screenshots in build/smoke-test/$game/ before opening the PR"
}

publish() {
  local pr="$1" before run
  [ -z "$(git status --porcelain)" ] || { echo "Uncommitted changes" >&2; exit 1; }
  scripts/merge_checked.sh "$pr" --wait
  git checkout -q master
  git pull -q --ff-only
  scripts/engine-release.sh "$project" --track internal

  latest() { gh run list --workflow release.yml --event workflow_dispatch --limit 1 --json databaseId --jq '.[0].databaseId'; }
  before="$(latest)"
  gh workflow run release.yml --ref master -f app="$game" -f action=promote -f from=internal -f track=beta -f listing=true
  for _ in $(seq 1 12); do
    sleep 5
    run="$(latest)"
    [ "$run" = "$before" ] || break
  done
  [ "$run" != "$before" ] || { echo "The promote run did not start: look at the Release workflow" >&2; exit 1; }
  gh run watch "$run" --exit-status --interval 15 >/dev/null
  echo "$game is in open testing"
}

case "$command" in
  prepare | publish) "$command" "$value" ;;
  *) echo "$usage" >&2; exit 1 ;;
esac
