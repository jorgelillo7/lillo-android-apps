# Pending work

What is still open, one line per item; the detail lives in the linked docs, PRs or `git log`.
Lines go once done. What shipped is in each app's `release-notes.md`.

**👤 you** · **🔨 ready to pick up** · **⏳ waiting on a date or a dependency**

---

| | What | When / waiting on |
|---|---|---|
| ⏳ | **Play's quality thresholds** (memory, code optimisation), enforced from February 2027: run `scripts/play_vitals.py` and compare | January 2027 |
| ⏳ | **Engine games to API 37**: today 36, from Godot 4.7.2's template (checked 2026-12-02: no Godot release targets 37 yet); move to a Godot whose template targets 37, re-export with `--aab`, smoke test | A Godot release targeting 37 · before Play's deadline (summer 2027) |
| ⏳ | **¿Hay jaleo? store captures**: `tools/capture_store_screenshots.sh` uses the Valencia match of 13 Dec 2026, which leaves the feed once past; pick days still in the feed before the next capture | Before the next capture |
| ⏳ | **Share-link factory**: every link-sharing app hand-writes its codec wrapper and well-formedness check, the Activity intake, the share sheet and the import toast (tournaments F2, F3), and Putt Dash's `LilloShareCode` and link plugin are its own; a core share-link feature would hold them | The next app or game that shares links |
| ⏳ | **More for Christmas** in christmas-countdown: grow the advent pool (activities, songs, public-domain villancicos), never during an Advent in progress. First make an addition leave the published years alone: today each year draws from one SplitMix stream over the whole pool (`AdventPlan.kt`, `leastUsed`/`shuffled`), so one new song or activity changes every year's plan from 2026 and turns `the2026CalendarNeverChanges` red. Give each entry the first year it joins the pool, or freeze published years as data; then correct the root CLAUDE.md line "Add advent activities or songs only outside December" | January to November |
| ⏳ | **Summandos on slower phones**: 1.3.3 draws lighter skeleton waves and stops the menu mascots during a run; the squad, most of a big level's triangles, is unchanged, since Godot's simplifier breaks its hoods below its 1,200-triangle level. If a slower phone still lags on 1.3.3: a "light graphics" setting (no outline, fewer soldiers drawn) or a purpose-made low-poly soldier | Word from a player on a slower phone with 1.3.3 |
| ⏳ | **¿Hoyo en uno? 1.3.1**: on `master` since #390 and not released: local play names every winner on a tie, and a Normal hole carried on keeps its ball. Ship it with the first players' feedback on 1.3: version bump, notes, a `release-notes.md` row, the smoke test on the emulator, `scripts/engine-release.sh engine/minigolf` | Feedback on 1.3 |
| ⏳ | **Kotlin 2.5.0** (Renovate #382): builds and passes every test and smoke test, but CodeQL's Kotlin extractor supports versions below 2.4.30 only, so the CodeQL check fails | A CodeQL release that supports Kotlin 2.5 |
