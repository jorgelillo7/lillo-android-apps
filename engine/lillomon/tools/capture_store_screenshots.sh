#!/usr/bin/env bash
# Captures Lillomon's raw store screenshots, drawn off-screen on the Mac: phone (1080x2424) into
# store/raw/<locale>/ and 10" tablet sideways (2560x1600) into store/raw-tablet/<locale>/, for
# tools/generate_store_assets.py. Every shot starts from a new game (--fresh), so none shows the
# player's own; each shot's caption is in generate_store_assets.py.
# Usage (repo root): engine/lillomon/tools/capture_store_screenshots.sh
set -euo pipefail

source "$(dirname "$0")/../../../scripts/engine_capture_lib.sh"   # engine_capture_each

game=engine/lillomon

capture_locale() {
  shot() { local name=$1; shift; scripts/engine-shot.sh --$device $game "$out/$name.png" 2.5 -- --fresh --lang=$lang "$@" >/dev/null; }
  shot 01-title
  shot 02-starters --screen=starters
  shot 03-map --at=valleaguado,12,8
  shot 04-fight --screen=rematch --party=pinzarro,chivasco,ciguin --level=9
  shot 05-wild --screen=wild --foe=chivasco --party=lagarroca,ciguin --level=6
  shot 06-bestiary --screen=bestiary --party=ciguin,cigona,cangrillo,pinzarro,chivasco,cardillo,erizal,parlotin,madejo,liebarro,chispin,lagarroca,nocturcio,latacol --level=8
}

engine_capture_each $game capture_locale
