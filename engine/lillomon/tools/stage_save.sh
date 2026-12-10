#!/bin/bash
# Puts a saved game on the emulator and opens it in Spanish: stage_save.sh <settings.cfg>
# (write one with stage_save.py). The game must be installed and the emulator rooted:
# `adb root` once after every emulator start, or the save is not replaced.
set -euo pipefail
source "$(dirname "$0")/../../../scripts/env.sh" >/dev/null 2>&1
PACKAGE=com.jorgelillo.lillomon
SAVE=/data/data/$PACKAGE/files/settings.cfg
"$ADB" root >/dev/null 2>&1 || true
"$ADB" shell am force-stop $PACKAGE
OWNER=$("$ADB" shell stat -c %u:%g /data/data/$PACKAGE/files | tr -d '\r')
"$ADB" push "$1" /data/local/tmp/staged.cfg >/dev/null
"$ADB" shell "cp /data/local/tmp/staged.cfg $SAVE; chown $OWNER $SAVE; chmod 600 $SAVE; restorecon $SAVE"
"$ADB" shell cmd locale set-app-locales $PACKAGE --locales es-ES
"$ADB" shell am start -W -n $PACKAGE/com.godot.game.GodotAppLauncher >/dev/null
sleep 11
# Play, then the first slot (Pixel_9_API_37, 1080x2424).
"$ADB" shell input tap 540 2262; sleep 2
"$ADB" shell input tap 432 1059; sleep 5
