# Pending work

What is still open, one line per item; the detail lives in the linked docs, PRs or `git log`.
Lines go once done. What shipped is in each app's `release-notes.md`.

**👤 you** · **🔨 ready to pick up** · **⏳ waiting on a date or a dependency**

---

| | What | When / waiting on |
|---|---|---|
| 👤 | **Try the latest round on the phones** once Google publishes it: Summandos 1.3.1 (the daily level, Recruit 1's hints, the closer camera, Alanegra at Captain 30 and Legend 10, the menu on a tablet), whos-lying 1.14 (the Christmas pack, the sample round, the impostor's last guess), slipper 1.7 (the first-run lesson, sharing the run of the day as a picture, the tablet home), League Cards 2.0.7 (the guided first shop, the JORNADA NUEVA tag), christmas-countdown 4.11, decision-wheel 1.9, tournaments 1.8 and stadium-events 1.5 (new icons and pictures). The six Compose apps' next release (a fix from this check, or the next feature) also ships the baseline profiles regenerated in #302 | Google's reviews |
| ⏳ | **Play's quality thresholds** (memory, code optimisation), enforced from February 2027: run `scripts/play_vitals.py` and compare | January 2027 |
| ⏳ | **Engine games to API 37**: today 36, from Godot 4.7.2's template (checked 2026-12-02: no Godot release targets 37 yet); move to a Godot whose template targets 37, re-export with `--aab`, smoke test | A Godot release targeting 37 · before Play's deadline (summer 2027) |
| 👤 | **Minigolf «¿Hoyo en uno?» to Play** (PR #305, not merged): run `scripts/new-upload-key.sh minigolf` in your terminal, then a signed APK and bundle; create the app `com.jorgelillo.minigolf` in Play Console with the forms in `engine/minigolf/OPERATIONS.md`; then merge #305, the privacy page `/privacy/minigolf/` and the `/g/` share page on jorgelillo7.github.io, listing and bundle as a production draft | You first (key, Play Console) |
| 🔨 | **Next game**: pull the pin (lava, gold, a trapped hero; its engine profile keeps 2D physics) · [docs/plans/fake-ad-games.md](docs/plans/fake-ad-games.md) | When you want |
| ⏳ | **More for Christmas** in christmas-countdown: grow the advent pool (activities, songs, public-domain villancicos), never during an Advent in progress | January to November |
