#!/usr/bin/env bash
# Captures Lillomon's raw store screenshots, drawn off-screen on the Mac: phone (1080x2424) into
# store/raw/<locale>/ and 10" tablet sideways (2560x1600) into store/raw-tablet/<locale>/, for
# tools/generate_store_assets.py. Every shot starts from a new game (--fresh), so none shows the
# player's own; each shot's caption is in generate_store_assets.py.
# The foldable set goes into store/raw-foldable/<locale>/.
# Usage (repo root): engine/lillomon/tools/capture_store_screenshots.sh [--foldables]   # only the foldable set
set -euo pipefail

source "$(dirname "$0")/../../../scripts/engine_capture_lib.sh"   # engine_capture_each

game=engine/lillomon
# Noon, and every creature a night owl: daylight on the map, and no temperament chip lit by the
# hour the capture ran at.
steady="--hour=12 --temper=trasnochador"

capture_locale() {
  shot() { local name=$1; shift; scripts/engine-shot.sh --$device $game "$out/$name.png" 2.5 -- --fresh --lang=$lang $steady "$@" >/dev/null; }
  shot 01-title
  shot 02-starters --screen=starters
  shot 03-map --at=valleaguado,12,8
  shot 04-fight --screen=rematch --party=pinzarro,chivasco,ciguin --level=9
  shot 05-wild --screen=wild --foe=chivasco --party=lagarroca,ciguin --level=6
  shot 06-bestiary --screen=bestiary --party=ciguin,cigona,cangrillo,pinzarro,chivasco,cardillo,erizal,parlotin,madejo,liebarro,chispin,lagarroca,nocturcio,latacol --level=8
  shot 07-park --at=parque,18,14
  shot 08-alcala --at=alcala,14,12
}

capture_foldables() {
  shot() { scripts/engine-shot.sh "$1" $game "$out/$2.png" 2.5 -- --fresh --lang=$lang $steady "${@:3}" >/dev/null; }
  shot --foldable 03-map --at=valleaguado,12,8
  shot --foldable-tall 05-wild --screen=wild --foe=chivasco --party=lagarroca,ciguin --level=6
  shot --foldable-cover 04-fight --screen=rematch --party=pinzarro,chivasco,ciguin --level=9
}

[ "${1:-}" = --foldables ] || engine_capture_each $game capture_locale
engine_capture_foldables $game capture_foldables
