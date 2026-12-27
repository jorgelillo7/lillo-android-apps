#!/usr/bin/env bash
# Screenshot of a game-engine project on the Mac, drawn by the real renderer:
#   scripts/engine-shot.sh [--landscape|--store|--tablet|--tablet-portrait|--foldable|--foldable-tall|--foldable-cover|--size <W>x<H>] \
#     [--progress <file.cfg>] engine/<game> <out.png> <seconds> [-- game options]
# Upright 540x1170 unless --landscape (1170x540) or --store (1080x2424, drawn off-screen at
# Play's phone size; the game's main scene must call LilloCapture.rehost) or --tablet (2560x1600,
# a 10" tablet sideways, the same way) or --tablet-portrait (1600x2560, the tablet upright), or a
# foldable in the shapes Play asks for: --foldable (2106x2106, a square inner screen), --foldable-tall
# (2016x2688, a 3:4 inner screen upright) and --foldable-cover (1260x2016, its 10:16 outer screen).
# --size draws any other shape off-screen (half of a split screen, a 10:9 fold). These four leave the
# room of a foldable's camera at the top.
# --progress shows the game with that settings.cfg (e.g. stars for a level map); without it, with the
# player's own. Either way the game runs on a copy, passed as --settings (LilloSettings.OPTION): a
# shot never writes the player's file, and shots may run side by side.
# Needs the screen unlocked: with it locked Godot draws nothing (use the emulator instead). With no
# picture it fails and prints Godot's errors, which are usually the reason (a script that does not
# compile), before blaming the screen.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
resolution="540x1170"
progress=""
shot_size=""
cutout=""
while [ $# -gt 0 ]; do
  case "$1" in
    --landscape) resolution="1170x540"; shift ;;
    --store) shot_size=1080x2424; shift ;;
    --tablet) shot_size=2560x1600; resolution="1170x540"; shift ;;
    --tablet-portrait) shot_size=1600x2560; resolution="600x960"; shift ;;
    --foldable) shot_size=2106x2106; resolution="600x600"; cutout=48; shift ;;
    --foldable-tall) shot_size=2016x2688; resolution="600x800"; cutout=48; shift ;;
    --foldable-cover) shot_size=1260x2016; resolution="600x960"; cutout=48; shift ;;
    --size) shot_size="$2"; resolution="600x600"; cutout=48; shift 2 ;;
    --progress) progress="$2"; shift 2 ;;
    *) break ;;
  esac
done
project="${1:?usage: scripts/engine-shot.sh [--landscape] [--progress f.cfg] engine/<game> <out.png> <seconds> [-- options]}"
out="$(cd "$(dirname "$2")" && pwd)/$(basename "$2")"
after="${3:?seconds after which to take the shot}"
shift 3
[ "${1:-}" = "--" ] && shift

name="$(sed -n 's/^config\/name="\(.*\)"/\1/p' "$project/project.godot")"
case "$(uname -s)" in
  Darwin) data="$HOME/Library/Application Support/Godot/app_userdata/$name" ;;
  *) data="${XDG_DATA_HOME:-$HOME/.local/share}/godot/app_userdata/$name" ;;
esac
sample="$(mktemp -d)"
trap 'rm -rf "$sample"' EXIT
if [ -n "$progress" ]; then
  cp "$progress" "$sample/settings.cfg"
elif [ -f "$data/settings.cfg" ]; then
  cp "$data/settings.cfg" "$sample/settings.cfg"
fi
set -- "$@" --settings="$sample/settings.cfg"
extra=()
[ -n "$shot_size" ] && extra=(--shot-size="$shot_size")
[ -n "$cutout" ] && extra+=(--shot-cutout="$cutout")
# A stale picture from an earlier run must not pass for this one, and Godot's own errors are what
# explain a missing picture (a script that does not compile leaves the game blank, not the screen).
rm -f "$out"
log="$(mktemp)"
status=0
# A game that fails every frame writes without end: past the cap the pipe closes and Godot stops.
# A game that keeps its command-line set-up out of the package has it in a scene of its own.
scene=()
[ -f "$project/staging.tscn" ] && scene=(res://staging.tscn)
timeout 120 "$root/scripts/godot.sh" --path "$project" ${scene[@]+"${scene[@]}"} --resolution "$resolution" --log-file "$sample/godot.log" -- \
  "$@" ${extra[@]+"${extra[@]}"} --shot="$out" --after="$after" 2>&1 | head -c 2097152 >"$log" || status=$?
# "Resources still in use at exit" is Godot tidying up after the shot, not a fault in the game.
errors="$(grep -v "still in use at exit" "$log" | grep -E -A1 "SCRIPT ERROR|Parse Error|^ERROR" | grep -v "^ *at: clear" | head -20 || true)"
if [ ! -f "$out" ]; then
  echo "No screenshot (Godot exit $status)." >&2
  [ -n "$errors" ] && echo "$errors" >&2 || echo "No Godot errors: is the screen locked?" >&2
  rm -f "$log"
  exit 1
fi
[ -n "$errors" ] && echo "$errors" >&2
rm -f "$log"
ls -lh "$out"
