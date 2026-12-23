#!/usr/bin/env bash
# Captures Putt Dash's raw store screenshots, drawn off-screen on the Mac: phone (1080x2424) into
# store/raw/<locale>/ and 10" tablet sideways (2560x1600) into store/raw-tablet/<locale>/, for
# tools/generate_store_assets.py. Friends in the table and ghosts come from --demo (made-up runs of
# the reference shots); progress from tools/samples/progress.cfg. engine-shot.sh restores the
# player's own save after each shot.
# The foldable set goes into store/raw-foldable/<locale>/.
# Usage (repo root): engine/minigolf/tools/capture_store_screenshots.sh [--foldables]   # only the foldable set
set -euo pipefail

source "$(dirname "$0")/../../../scripts/engine_capture_lib.sh"   # engine_capture_each

game=engine/minigolf
progress=$game/tools/samples/progress.cfg
# The same player with "Calm camera" on, for a shot in the still overview.
calm="$(mktemp)"
trap 'rm -f "$calm"' EXIT
cp $progress "$calm"
echo "calm=true" >> "$calm"
capture_locale() {
  shot() { scripts/engine-shot.sh --$device --progress $progress "$@" >/dev/null; }
  shot_calm() { scripts/engine-shot.sh --$device --progress "$calm" "$@" >/dev/null; }
  # Sideways the clock sits over the far end of a straight hole: the tablet aims on the bend.
  if [ "$device" = tablet ]; then
    shot $game "$out/01-aim.png" 3.2 -- --lang=$lang --hole=meadow-2 --aim=-90,0.7 --aim-pull=0
  else
    # The drag held pulls the camera out over the whole hole: the windmill and the fountain whole.
    shot $game "$out/01-aim.png" 3.2 -- --lang=$lang --hole=meadow-6 --aim=-90,0.7 --aim-pull=1
  fi
  # Sideways the still overview keeps the cup, the ghosts reaching it and the lighthouse clear of
  # the HUD; the chase would put the cup under the hole's name.
  if [ "$device" = tablet ]; then
    shot_calm $game "$out/02-ghosts.png" 3.9 -- --lang=$lang --demo --daily
  else
    shot $game "$out/02-ghosts.png" 3.9 -- --lang=$lang --demo --daily
  fi
  shot $game "$out/03-table.png" 3 -- --lang=$lang --demo --table
  # The lighthouse whole and the cup clear of the clock: upright from the tee, sideways from the
  # left of the tee, where the lighthouse does not stand in front of the cup.
  if [ "$device" = tablet ]; then
    shot $game "$out/04-lighthouse.png" 3.2 -- --lang=$lang --hole=coast-5 --ball=1.3,7.6 --aim=-85,0.75 --aim-pull=0
  else
    shot $game "$out/04-lighthouse.png" 3.2 -- --lang=$lang --hole=coast-5 --aim=224,0.9 --aim-pull=0
  fi
  shot $game "$out/05-party.png" 3 -- --lang=$lang --party-card
  # The night twist's lighthouse with its beam: upright from midway up the hole, sideways in the
  # still overview ("Calm camera"), which frames the landmark whole.
  if [ "$device" = tablet ]; then
    shot_calm $game "$out/06-night.png" 3.5 -- --lang=$lang --hole=coast-1 --twist=night
  else
    shot $game "$out/06-night.png" 3.5 -- --lang=$lang --hole=coast-1 --twist=night --ball=3,5 --ball-from=3,9 \
      --aim=-90,0.6 --aim-pull=0
  fi
  shot $game "$out/07-map.png" 3 -- --lang=$lang --map=1
  shot $game "$out/08-result.png" 3 -- --lang=$lang --round-result
}

# Clear of the HUD in each shape: the windmill on the square inner screen, the lighthouse on the 3:4
# one, the table on the outer screen.
capture_foldables() {
  shot() { scripts/engine-shot.sh "$1" --progress $progress $game "$out/$2.png" "$3" -- --lang=$lang "${@:4}" >/dev/null; }
  shot --foldable 01-aim 3.2 --hole=meadow-6 --aim=-90,0.7 --aim-pull=1
  shot --foldable-tall 04-lighthouse 3.2 --hole=coast-5 --aim=224,0.9 --aim-pull=0
  shot --foldable-cover 03-table 3 --demo --table
}

[ "${1:-}" = --foldables ] || engine_capture_each $game capture_locale
engine_capture_foldables $game capture_foldables
