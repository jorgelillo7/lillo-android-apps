# Pending work

What is still open, one line per item; the detail lives in the linked docs, PRs or `git log`.
Lines go once done. What shipped is in each app's `release-notes.md`.

**👤 you** · **🔨 ready to pick up** · **⏳ waiting on a date or a dependency**

---

| | What | When / waiting on |
|---|---|---|
| 👤 | **Try everything on the phones** once Google has them live: whos-lying 1.11 (every mode, "Seguir partida"), the 2026-11-15 round (About sideways, reminders with the app closed in christmas-countdown and stadium-events), stadium-events with the family, Summandos 1.1 (Endless, the seven taps) | Google's reviews |
| 👤 | **League Cards 2.0 on the league's phones**: once Google has it live, check the update keeps each player's 1.x record and that a tournament and the week's jornada (and its `/j/` link) work | Google's review |
| ⏳ | **Retire the Compose league-cards** (`apps/league-cards`, its private deck step and secret) and move the 2.0 specs into `openspec/specs/` · [tasks.md § 5–6](openspec/changes/league-cards-gran-lloron/tasks.md) | 2.0 live in production |
| ⏳ | **Play's quality thresholds** (memory, code optimisation), enforced from February 2027: run `scripts/play_vitals.py` and compare | January 2027 |
| ⏳ | **Engine games to API 37**: today 36, from Godot 4.7.2's template; move to a Godot whose template targets 37, re-export with `--aab`, smoke test | A Godot release targeting 37 · before Play's deadline (summer 2027) |
| 🔨 | **Next game**: pull the pin (lava, gold, a trapped hero; its engine profile keeps 2D physics) · [docs/plans/fake-ad-games.md](docs/plans/fake-ad-games.md) | When you want |
| ⏳ | **More for Christmas** in christmas-countdown: grow the advent pool (activities, songs, public-domain villancicos), never during an Advent in progress | January to November |
