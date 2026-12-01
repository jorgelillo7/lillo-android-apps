# Pending work

What is still open, one line per item; the detail lives in the linked docs, PRs or `git log`.
Lines go once done. What shipped is in each app's `release-notes.md`.

**👤 you** · **🔨 ready to pick up** · **⏳ waiting on a date or a dependency**

---

| | What | When / waiting on |
|---|---|---|
| 👤 | **Try everything on the phones** once Google has them live: whos-lying 1.11 (every mode, "Seguir partida"), the 2026-11-15 round (About sideways, reminders with the app closed in christmas-countdown and stadium-events), stadium-events with the family, Summandos 1.1 (Endless, the seven taps) | Google's reviews |
| 👤 | **League Cards 2.0.6 and slipper 1.6 on the phones** once Google publishes them: League Cards (the home says "versión 2.0.6"): a tournament with ¡VAMOS!, the "Cómo ganar" help, sharing the chronicle as a picture, and a friend's `/j/` link opening the game with his code; slipper: the new art, the táper, the TV remote and a golden croqueta | Google's review |
| 🔨 | **Close whos-lying 1.12** (merged in #279, not released): (1) small fixes from the pass: the emojis left in the rules and settings sheets and the summary chips, and the podium winner's red circle on the red background; (2) a fresh look on the emulator at every screen in both languages and with large font; (3) release: `gh workflow run release.yml -f app=whos-lying -f action=upload -f track=internal -f listing=true`, then the promote to production and its approval link. Web icon already updated (#31); privacy unchanged (no new permission or data). Plan: [docs/plans/whos-lying-art-pass.md](docs/plans/whos-lying-art-pass.md) | Next session |
| 🔨 | **Summandos art pass with the `designer` role** (Blender + Gemini), as League Cards 2.0.4, slipper 1.6 and whos-lying 1.12 | After whos-lying |
| ⏳ | **Play's quality thresholds** (memory, code optimisation), enforced from February 2027: run `scripts/play_vitals.py` and compare | January 2027 |
| ⏳ | **Engine games to API 37**: today 36, from Godot 4.7.2's template; move to a Godot whose template targets 37, re-export with `--aab`, smoke test | A Godot release targeting 37 · before Play's deadline (summer 2027) |
| 🔨 | **Next game**: pull the pin (lava, gold, a trapped hero; its engine profile keeps 2D physics) · [docs/plans/fake-ad-games.md](docs/plans/fake-ad-games.md) | When you want |
| ⏳ | **More for Christmas** in christmas-countdown: grow the advent pool (activities, songs, public-domain villancicos), never during an Advent in progress | January to November |
