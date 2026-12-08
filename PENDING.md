# Pending work

What is still open, one line per item; the detail lives in the linked docs, PRs or `git log`.
Lines go once done. What shipped is in each app's `release-notes.md`.

**👤 you** · **🔨 ready to pick up** · **⏳ waiting on a date or a dependency**

---

| | What | When / waiting on |
|---|---|---|
| ⏳ | **Play's February 2027 requirements** ([Play help 17492799](https://support.google.com/googleplay/android-developer/answer/17492799)): 16 KB pages (updates refused without them; `verify-bundle.sh` now fails on it) and DEX optimisation (25 %, only above 10 MB of DEX, 50 MB for games; ours are 3 to 5 MB) are met. Memory (anonymous RSS + swap: 2.00 GB apps, 2.25 GB games in the foreground on a 4 GB phone) and bitmap memory (200 MB in the background) are field metrics Play has no data for yet: measure the three engine games on the owner's phone (`adb shell dumpsys meminfo <package>` in the heaviest scene and after 30 s in the background, figures into each `OPERATIONS.md`), add the memory metric sets to `scripts/play_vitals.py`, and look for warnings in Play Console (Android vitals → Memory) | January 2027 |
| ⏳ | **Foldable screenshots and large screens**: Play requires foldable screenshots from April 2027 (apps 3 foldable + 2 phone, games 3 + 1; the listings have phone and tablet ones only) and adaptive quality Tier 3 to publish (apps April 2027, games August 2027): capture them for the nine apps (`scripts/capture_lib.sh`, `scripts/engine-shot.sh`) and check each app against the Tier 3 list ([announcement](https://developer.android.com/blog/posts/google-play-adaptive-quality-standards)) | Before April 2027 |
| ⏳ | **Engine games to API 37**: today 36, from Godot 4.7.2's template (checked 2026-12-02: no Godot release targets 37 yet); move to a Godot whose template targets 37, re-export with `--aab`, smoke test | A Godot release targeting 37 · before Play's deadline (summer 2027) |
| ⏳ | **¿Hay jaleo? store captures**: `tools/capture_store_screenshots.sh` uses the Valencia match of 13 Dec 2026, which leaves the feed once past; pick days still in the feed before the next capture | Before the next capture |
| ⏳ | **Share-link factory**: every link-sharing app hand-writes its codec wrapper and well-formedness check, the Activity intake, the share sheet and the import toast (tournaments F2, F3), and Putt Dash's `LilloShareCode` and link plugin are its own; a core share-link feature would hold them | The next app or game that shares links |
| ⏳ | **More for Christmas** in christmas-countdown: grow the advent pool (activities, songs, public-domain villancicos), never during an Advent in progress. First make an addition leave the published years alone: today each year draws from one SplitMix stream over the whole pool (`AdventPlan.kt`, `leastUsed`/`shuffled`), so one new song or activity changes every year's plan from 2026 and turns `the2026CalendarNeverChanges` red. Give each entry the first year it joins the pool, or freeze published years as data; then correct the root CLAUDE.md line "Add advent activities or songs only outside December" | January to November |
| ⏳ | **Summandos on slower phones**: 1.3.3 draws lighter skeleton waves and stops the menu mascots during a run; the squad, most of a big level's triangles, is unchanged, since Godot's simplifier breaks its hoods below its 1,200-triangle level. If a slower phone still lags on 1.3.3: a "light graphics" setting (no outline, fewer soldiers drawn) or a purpose-made low-poly soldier | Word from a player on a slower phone with 1.3.3 |
| ⏳ | **Kotlin 2.5.0** (Renovate #382): builds and passes every test and smoke test, but CodeQL's Kotlin extractor supports versions below 2.4.30 only, so the CodeQL check fails | A CodeQL release that supports Kotlin 2.5 |
