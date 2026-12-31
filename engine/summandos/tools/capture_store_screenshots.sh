#!/usr/bin/env bash
# Captures Summandos' raw store screenshots, drawn off-screen on the Mac: phone (1080x2424) into
# store/raw/<locale>/ and 10" tablet sideways (2560x1600) into store/raw-tablet/<locale>/, for
# tools/generate_store_assets.py. The boss is Recruit 15's, the one at the top Captain 30's; the
# battle, Legend and Endless shots show other squad colours, the Endless one night mode. Each shot's
# caption is in generate_store_assets.py, one claim each, and the claim is in the picture.
# The foldable set goes into store/raw-foldable/<locale>/.
# Usage (repo root): engine/summandos/tools/capture_store_screenshots.sh [--foldables]   # only the foldable set
set -euo pipefail

source "$(dirname "$0")/../../../scripts/engine_capture_lib.sh"   # engine_capture_each

game=engine/summandos
progress=$game/tools/samples/progress-all.cfg

capture_locale() {
  shot() { scripts/engine-shot.sh --$device --progress "$1" $game "$out/$2.png" "$3" -- --lang=$lang "${@:4}" >/dev/null; }
  play() { shot $progress "$1" "$2" --mode=play --autosteer "${@:3}"; }
  shot $game/tools/samples/progress-easy.cfg 01-menu 2.5
  play 02-gates 11 --difficulty=easy --level=20
  play 03-boss 24.8 --difficulty=easy --level=15
  shot $progress 04-battle 5 --mode=stress --squad=sky
  play 05-top 50 --difficulty=adult --level=30
  play 06-think 30 --difficulty=expert --level=10 --squad=lime
  shot $progress 07-levels 2.5 --levels
  shot $progress 08-endless 12 --endless --level=24 --autosteer --palette=night --squad=sky
}

capture_foldables() {
  shot() { scripts/engine-shot.sh "$1" --progress $progress $game "$out/$2.png" "$3" -- --lang=$lang "${@:4}" >/dev/null; }
  shot --foldable 04-battle 5 --mode=stress --squad=sky
  shot --foldable-tall 02-gates 11 --mode=play --difficulty=easy --level=20 --autosteer
  shot --foldable-cover 03-boss 24.8 --mode=play --difficulty=easy --level=15 --autosteer
}

[ "${1:-}" = --foldables ] || engine_capture_each $game capture_locale
engine_capture_foldables $game capture_foldables
