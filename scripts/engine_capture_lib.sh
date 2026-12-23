# The loop of an engine game's store-screenshot capture (tools/capture_store_screenshots.sh).
# Source it, define a function that takes the game's shots, and hand it over:
#
#   source "$(dirname "$0")/../../../scripts/engine_capture_lib.sh"
#   shots() { scripts/engine-shot.sh --$device $game "$out/01-menu.png" 2.5 -- --lang=$lang; }
#   engine_capture_each engine/<game> shots
#
# The function runs once per device (the phone, "store", then the 10" "tablet") and locale
# (es-ES, then en-US), with `device`, `locale`, `lang` and `out` (that device's raw folder for the
# locale, created) set. The raw PNGs from the last capture are deleted first.

# shellcheck disable=SC2034  # device, locale, lang and out are read by the calling script's function
engine_capture_each() {
  local game="$1" callback="$2" pair
  rm -f "$game"/store/raw/*/*.png "$game"/store/raw-tablet/*/*.png
  for device in store tablet; do
    for pair in es-ES:es en-US:en; do
      locale=${pair%%:*}
      lang=${pair##*:}
      out=$game/store/raw/$locale
      [ "$device" = tablet ] && out=$game/store/raw-tablet/$locale
      mkdir -p "$out"
      "$callback"
      echo "$device $locale done"
    done
  done
}

# The foldable set, three shots, each in one of the shapes Play asks a game for: runs the function per
# locale with `locale`, `lang` and `out` (store/raw-foldable/<locale>/, emptied first) set. The function
# picks each shot's shape with engine-shot.sh's --foldable, --foldable-tall and --foldable-cover.
engine_capture_foldables() {
  local game="$1" callback="$2" pair
  rm -f "$game"/store/raw-foldable/*/*.png
  for pair in es-ES:es en-US:en; do
    locale=${pair%%:*}
    lang=${pair##*:}
    out=$game/store/raw-foldable/$locale
    mkdir -p "$out"
    "$callback"
    echo "foldable $locale done"
  done
}
