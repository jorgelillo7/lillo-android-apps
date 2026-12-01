# Pending work

What is still open, one line per item; the detail lives in the linked docs, PRs or `git log`.
Lines go once done. What shipped is in each app's `release-notes.md`.

**👤 you** · **🔨 ready to pick up** · **⏳ waiting on a date or a dependency**

---

| | What | When / waiting on |
|---|---|---|
| 👤 | **Try everything on the phones** once Google has them live: whos-lying 1.12 (the new look: every screen and both languages), the 2026-11-15 round (About sideways, reminders with the app closed in christmas-countdown and stadium-events), stadium-events with the family, Summandos 1.1 (Endless, the seven taps) | Google's reviews |
| 👤 | **League Cards 2.0.6 and slipper 1.6 on the phones** once Google publishes them: League Cards (the home says "versión 2.0.6"): a tournament with ¡VAMOS!, the "Cómo ganar" help, sharing the chronicle as a picture, and a friend's `/j/` link opening the game with his code; slipper: the new art, the táper, the TV remote and a golden croqueta | Google's review |
| 👤 | **Try the 2026-12-01 round on the phones** once Google publishes it: Summandos 1.2 (the new look, Alanegra the dragon at Captain 30 and Legend 10, bosses by strength, the new icon), whos-lying 1.13 (icon), christmas-countdown 4.11 (pictures, also on a tablet sideways), decision-wheel 1.9 (the game-show wheel), tournaments 1.8 (pictures, the empty podium), stadium-events 1.5 (pictures on the answer) | Google's reviews |
| 👤 | **ChuckBot's Telegram photo**: set the new icon in BotFather by hand (`scripts/generate_web_icons.py site <dir>` in lillorepo writes `chucknorris-bot-512.png`) | When you want |
| 🔨 | **interactive_fiction ("Historias") deploy** with its new icon: `npm run deploy` in lillorepo `packages/interactive_fiction`, which needs the author's published sources | When the sources are at hand |
| 🔨 | **Games' improvements** from the December listing audit, ranked per game · [docs/plans/games-improvements.md](docs/plans/games-improvements.md) | When you want |
| 🔨 | **stadium-events store gallery**: the screens still predate 1.5's pictures (a live capture today shows only quiet days, which the captions do not fit); recapture on a week with a match, a doubtful day and a final, as the captions need | A week with varied days |
| 🔨 | **Baseline profiles** for christmas-countdown, decision-wheel, tournaments and stadium-events after their drawn pictures (`scripts/generate-baseline-profiles.sh <app>`) | Before their next release |
| ⏳ | **Play's quality thresholds** (memory, code optimisation), enforced from February 2027: run `scripts/play_vitals.py` and compare | January 2027 |
| ⏳ | **Engine games to API 37**: today 36, from Godot 4.7.2's template; move to a Godot whose template targets 37, re-export with `--aab`, smoke test | A Godot release targeting 37 · before Play's deadline (summer 2027) |
| 🔨 | **Next game**: pull the pin (lava, gold, a trapped hero; its engine profile keeps 2D physics) · [docs/plans/fake-ad-games.md](docs/plans/fake-ad-games.md) | When you want |
| ⏳ | **More for Christmas** in christmas-countdown: grow the advent pool (activities, songs, public-domain villancicos), never during an Advent in progress | January to November |
