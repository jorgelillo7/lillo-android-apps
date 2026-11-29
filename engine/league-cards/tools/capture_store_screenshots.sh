#!/usr/bin/env bash
# Captures El Gran Llorón's raw store screenshots, drawn off-screen on the Mac at Play's phone size
# (1080x2424), into store/raw/<locale>/ for tools/generate_store_assets.py. The game is in Spanish,
# so the English listing shows the same shots under English headlines.
# Usage (repo root): engine/league-cards/tools/capture_store_screenshots.sh
set -euo pipefail

game=engine/league-cards
out=$game/store/raw/es-ES
mkdir -p "$out"
shot() { scripts/engine-shot.sh --store "$@" >/dev/null; }
shot $game "$out/01-shop.png" 1.8 -- --demo --seed=3 --me=ruben
shot $game "$out/02-clash.png" 6.0 -- --demo --seed=3 --me=ruben
shot $game "$out/03-draw.png" 0.9 -- --demo --seed=3 --me=ruben
shot $game "$out/04-who.png" 1.5 -- --screen=who
shot $game "$out/05-home.png" 1.5 -- --me=gafe
rm -rf "$game/store/raw/en-US"
cp -R "$out" "$game/store/raw/en-US"
echo "store screenshots done"
