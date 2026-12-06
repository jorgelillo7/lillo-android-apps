#!/usr/bin/env bash
# Snaps every Gemini draft in tools/art/drafts/ to its 1x sprite, then rebuilds sprites.txt.
# Usage (repo root): apps/slipper/tools/art/snap_all.sh
set -euo pipefail
cd "$(dirname "$0")/../../../.."
PY="${PY:-.venv/bin/python}"
D=apps/slipper/tools/art/drafts
snap() { "$PY" apps/slipper/tools/art/snap_sprite.py "$@" --dark-share 35 | tail -1; }

# Characters
snap $D/grandma.png $D/sprites/grandma_throw.png --height 48
snap $D/grandma_run_1.png $D/sprites/grandma_run_1.png --height 48
snap $D/grandma_run_2.png $D/sprites/grandma_run_2.png --height 48
snap $D/grandma_states_sheet.png $D/sprites/grandma_catch.png --height 50 --frame 1
snap $D/grandma_states_sheet.png $D/sprites/grandma_face.png --height 22 --frame 2
for i in 1 2 3 4; do snap $D/kid_run_sheet.png $D/sprites/kid_run_$i.png --scale 10.12 --frame $i; done
snap $D/kid_jump.png $D/sprites/kid_jump.png --height 40
snap $D/kid_states_sheet.png $D/sprites/kid_fall.png --scale 11 --frame 1
snap $D/kid_states_sheet.png $D/sprites/kid_land.png --scale 11 --frame 2
snap $D/kid_states_sheet.png $D/sprites/kid_stumble.png --scale 11 --columns 690,1076
snap $D/kid_caught.png $D/sprites/kid_caught.png --height 44
"$PY" apps/slipper/tools/art/snap_sprite.py $D/slipper.png $D/sprites/slipper.png --height 15 --flip --min-island 2 | tail -1

# Furniture: about 0.275 world units per pixel, like the characters
snap $D/furniture_sheet.png $D/sprites/chair.png --height 29 --columns 0,330 --rows 0,380
snap $D/furniture_sheet.png $D/sprites/stool.png --height 18 --columns 330,600 --rows 0,380
snap $D/furniture_sheet.png $D/sprites/table.png --height 36 --columns 0,600 --rows 380,768
snap $D/furniture_sheet.png $D/sprites/sofa.png --height 26 --columns 580,1376

# Wall decoration and the croqueta
i=1
for spec in window:39 frame:26 clock:22 shelf:22 plant:35 cabinet:24 lamp:24; do
  snap $D/decor_sheet.png "$D/sprites/${spec%%:*}.png" --height "${spec##*:}" --frame $i
  i=$((i + 1))
done

# Prizes, and the croqueta lying down to fit its hit box
snap $D/prizes_sheet.png $D/sprites/tupper.png --height 12 --frame 1
"$PY" apps/slipper/tools/art/snap_sprite.py $D/prizes_sheet.png $D/sprites/remote.png --height 13 --frame 2 \
  --min-island 1 --dark-share 60 | tail -1
"$PY" apps/slipper/tools/art/snap_sprite.py $D/prizes_sheet.png $D/sprites/tv.png --height 17 --frame 3 \
  --min-island 1 --dark-share 20 | tail -1
snap $D/prizes_sheet.png $D/sprites/croqueta_gold.png --height 10 --frame 4
snap $D/prizes_sheet.png $D/sprites/croqueta.png --height 10 --frame 5


"$PY" apps/slipper/tools/art/build_sprites.py
