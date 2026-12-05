#!/usr/bin/env bash
# Captures El Gran Llorón's raw store screenshots, drawn off-screen on the Mac at Play's phone size
# (1080x2424) into store/raw/<locale>/, and upright tablet shots (1600x2560) into
# store/raw-tablet/<locale>/, for tools/generate_store_assets.py. The game is in Spanish,
# so the English listing shows the same shots under English headlines.
# Usage (repo root): engine/league-cards/tools/capture_store_screenshots.sh
set -euo pipefail

game=engine/league-cards
out=$game/store/raw/es-ES
rm -rf "$game/store/raw" "$game/store/raw-tablet"
mkdir -p "$out"
shot() { scripts/engine-shot.sh --store "$@" >/dev/null; }  # phone, 1080x2424
shot $game "$out/01-shoot.png" 2.5 -- --me=ruben --screen=shoot --seed=7
shot $game "$out/02-pick.png" 3.0 -- --me=ruben --screen=pick --seed=7
shot $game "$out/03-bracket.png" 2.0 -- --me=ruben --screen=bracket --seed=7
shot $game "$out/04-curtain.png" 2.0 -- --screen=curtain
shot $game "$out/05-home.png" 2.5 -- --me=ruben
tab=$game/store/raw-tablet/es-ES
mkdir -p "$tab"
shot() { scripts/engine-shot.sh "$@" >/dev/null; }
# Six upright shots, dealt out by generate_store_assets.py: odd ones to 10", even ones to 7".
shot --tablet-portrait $game "$tab/01-shoot.png" 2.5 -- --me=ruben --screen=shoot --seed=7
shot --tablet-portrait $game "$tab/02-pick.png" 3.0 -- --me=ruben --screen=pick --seed=7
shot --tablet-portrait $game "$tab/03-bracket.png" 2.0 -- --me=lucen --screen=bracket --seed=11
shot --tablet-portrait $game "$tab/04-curtain.png" 2.0 -- --screen=curtain
shot --tablet-portrait $game "$tab/05-home.png" 2.5 -- --me=pablo
shot --tablet-portrait $game "$tab/06-who.png" 2.0 -- --screen=who
for kind in raw raw-tablet; do
  rm -rf "$game/store/$kind/en-US"
  cp -R "$game/store/$kind/es-ES" "$game/store/$kind/en-US"
done
echo "store screenshots done"
