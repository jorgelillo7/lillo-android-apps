#!/usr/bin/env bash
# Builds an engine game's signed Play bundle on this Mac and uploads it with its `play/` module:
#   scripts/engine-release.sh engine/<game> [--track internal|beta] [--draft] [--listing] [--dry-run]
# A game's bundle is built here, not in the Release workflow: it needs
# the slim engine template built from Godot's source, and may carry models from bought packs, which
# never leave this machine. It
# uploads to internal testing (the default) or open testing (--track beta), never to production:
# production goes through the Release workflow's promote, which waits for the owner's approval like
# every other app's (gh workflow run release.yml -f app=<game> -f action=promote -f track=production).
#
# Needs the game's keystore.properties (scripts/new-upload-key.sh), any models it
# fetches (scripts/engine-assets.sh) and the Play service account (~/.config/lillo-android-apps/). Run the
# game's tools/smoke_test.sh first. Refuses uncommitted changes in the game or engine/core, an
# upload from anything but origin/master (--dry-run builds from any clean branch) and, for a game
# with an engine profile, a build without its slim engine. Tags the commit as
# <game>/v<versionCode> and pushes the tag; a failed push fails the run.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
project="${1:?usage: scripts/engine-release.sh engine/<game> [--track internal|beta] [--draft] [--listing] [--dry-run]}"
shift
track=internal
draft=false
listing=false
dry_run=false
while [ $# -gt 0 ]; do
  case "$1" in
    --track)
      track="${2:-}"
      case "$track" in
        internal|beta) shift ;;
        production) echo "no --track production: upload to internal or beta, then promote to production with the Release workflow (it waits for the owner's approval)" >&2; exit 1 ;;
        *) echo "--track takes internal or beta (open testing)" >&2; exit 1 ;;
      esac ;;
    --draft) draft=true ;;
    --listing) listing=true ;;
    --dry-run) dry_run=true ;;
    *) echo "unknown option $1" >&2; exit 1 ;;
  esac
  shift
done

cd "$root"
game="$(basename "$project")"
module=":engine:$game:play"
[ -f "$project/keystore.properties" ] || { echo "$project/keystore.properties missing: the bundle must be signed with the upload key" >&2; exit 1; }
# The game links engine/core through a symlink git status does not follow: check both folders.
[ -z "$(git status --porcelain -- "$project" engine/core)" ] || { echo "$project or engine/core has uncommitted changes: release from a clean master" >&2; exit 1; }
# A dry run may build and check a bundle from any clean branch; an upload only from origin/master.
if ! $dry_run; then
  git fetch -q origin master
  [ "$(git rev-parse HEAD)" = "$(git rev-parse origin/master)" ] || { echo "HEAD is not origin/master: release from a clean, up-to-date master" >&2; exit 1; }
fi
if [ -f "$project/engine-profile.py" ] && [ ! -f "$project/export/template-release.apk" ]; then
  echo "$project has an engine profile but no slim engine: run scripts/engine-template.sh $project first" >&2
  exit 1
fi
code="$(sed -n 's/^version\/code=//p' "$project/export_presets.cfg")"

scripts/engine-assets.sh "$project"
scripts/engine-export.sh --aab "$project"
scripts/verify-bundle.sh "$project/export/$game.aab"
$dry_run && { echo "Dry run: $game versionCode $code built and checked, nothing uploaded"; exit 0; }

# shellcheck source=env.sh
source "$root/scripts/env.sh" >/dev/null
publish=("$module:publishReleaseBundle" --artifact-dir "$project/export" --track "$track")
$draft && publish+=(--release-status draft)
./gradlew "${publish[@]}"
if $listing; then
  ./gradlew "$module:publishReleaseListing"
fi

tag="$game/v$code"
git rev-parse -q --verify "refs/tags/$tag" >/dev/null || git tag "$tag"
git push origin "$tag"
echo "$game versionCode $code uploaded to $track$($draft && echo ' as a draft')"
