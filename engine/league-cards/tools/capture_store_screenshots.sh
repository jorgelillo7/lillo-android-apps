#!/usr/bin/env bash
# Captures El Gran Llorón's raw store screenshots, drawn off-screen on the Mac at Play's phone size
# (1080x2424) into store/raw/<locale>/, and upright tablet shots (1600x2560) into
# store/raw-tablet/<locale>/, for tools/generate_store_assets.py. The game is in Spanish,
# so the English listing shows the same shots under English headlines.
# Usage (repo root): engine/league-cards/tools/capture_store_screenshots.sh
set -euo pipefail

game=engine/league-cards
# The home reads the save: a sample with this week's friends' codes in, never the Mac's own.
sample="$(mktemp -t league-jornada)"
trap 'rm -f "$sample"' EXIT
scripts/godot.sh --headless --path $game --script res://tools/sample_jornada.gd -- "$sample" >/dev/null
out=$game/store/raw/es-ES
mkdir -p "$out"
shot() { scripts/engine-shot.sh --store "$@" >/dev/null; }  # phone, 1080x2424
shot $game "$out/01-shop.png" 1.8 -- --demo --seed=3 --me=ruben
shot $game "$out/02-clash.png" 6.0 -- --demo --seed=3 --me=ruben
shot $game "$out/03-draw.png" 0.9 -- --demo --seed=3 --me=ruben
shot $game "$out/04-who.png" 1.5 -- --screen=who
shot --progress "$sample" $game "$out/05-home.png" 1.5 -- --me=gafe
tab=$game/store/raw-tablet/es-ES
mkdir -p "$tab"
shot() { scripts/engine-shot.sh "$@" >/dev/null; }
# Upright on tablets too (the game is locked to portrait): 1600x2560.
# Six shots, dealt out by generate_store_assets.py: odd ones to 10", even ones to 7".
shot --tablet-portrait $game "$tab/01-shop.png" 1.8 -- --demo --seed=3 --me=ruben
shot --tablet-portrait $game "$tab/02-clash.png" 6.0 -- --demo --seed=3 --me=ruben
shot --tablet-portrait $game "$tab/03-draw.png" 0.9 -- --demo --seed=7 --me=gafe
shot --tablet-portrait $game "$tab/04-who.png" 1.5 -- --screen=who
shot --tablet-portrait --progress "$sample" $game "$tab/05-home.png" 1.5 -- --me=pablo
shot --tablet-portrait $game "$tab/06-clash.png" 6.5 -- --demo --seed=11 --me=lucen
for kind in raw raw-tablet; do
  rm -rf "$game/store/$kind/en-US"
  cp -R "$game/store/$kind/es-ES" "$game/store/$kind/en-US"
done
echo "store screenshots done"
