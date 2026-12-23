# Busy day? Metropolitano — Operations

Run from the **repo root** after `source scripts/env.sh`. Repo-wide commands and scripts:
[docs/operations.md](../../docs/operations.md).

Module paths: app `:apps:stadium-events:app`, logic `:apps:stadium-events:domain`.
Package: `com.jorgelillo.stadiumevents`.

## Develop

| Task | Command |
|---|---|
| Unit tests | `./gradlew :apps:stadium-events:domain:test :apps:stadium-events:app:testDebugUnitTest` |
| Screenshot tests | `./gradlew :apps:stadium-events:app:verifyRoborazziDebug` (re-record: `recordRoborazziDebug`) |
| Lint | `./gradlew :apps:stadium-events:app:lintDebug` |
| Install debug | `./gradlew :apps:stadium-events:app:installDebug` |
| Smoke test (release) | `apps/stadium-events/tools/smoke_test.sh` (needs internet on the emulator) |
| Regenerate icons (from tools/art/icon.png) | `.venv/bin/python apps/stadium-events/tools/generate_icon.py` |
| Redraw art with Gemini (billed per image; prompts in tools/art/prompts/) | `.venv/bin/python apps/stadium-events/tools/art/illustrations.py [id ...]` |
| Store screenshots | emulator running, with internet: `apps/stadium-events/tools/capture_store_screenshots.sh` (and `CAPTURE_DEVICE=tablet …`; `--foldables` for the foldable set alone, which a phone run takes too), check `store/raw*/`, then `.venv/bin/python apps/stadium-events/tools/generate_store_assets.py`. The widget's screenshot (`05-widget`) is drawn, not captured (a launcher can't be made to place a widget reliably): `.venv/bin/python apps/stadium-events/tools/compose_widget_screenshot.py` redraws it from the widget's layout and Android Studio's Roboto; run it when the widget's look or texts change. The widget picker's picture up to Android 11 (`res/drawable-nodpi/widget_preview.png`, `-es-` for Spanish) is the screenshot test's `widget_calm_light.png` / `widget_calm_es.png`: copy it again then too. `tools/capture_days.py` picks the days it moves the clock to from the published feed, and stops the capture when the feed lacks one of the kinds of day it shows |
| Baseline profile | emulator running: `scripts/generate-baseline-profiles.sh stadium-events` |
| Try the reminders | the day before an event in the feed, set the emulator's clock to 18:57 (`scripts/emulator.sh date MMDD1857YYYY`), open the app once, press HOME and kill its process (`$ADB shell am kill com.jorgelillo.stadiumevents`, never `force-stop`, which drops the job): the evening reminder arrives at 19:00. For the morning one, the event day at 08:57 with nothing shown the evening before (clear the app's data first). Change the clock before the app's process starts: a running process keeps the job it planned |

UI test tags (`scripts/tap-text.sh`): `answer`, `today` (on an event day), `loading`, `upcoming_<event id>` (its sheet: `share_event`, `official_page`), `stale` (events checked too long ago), `retry`, `reminders_on` (when the reminders are off), `about`; from core, `widget_card` and `widget_add` (the widget offer) and `about_sheet`.

## The feed

`https://jorgelillo7.github.io/stadium/events.json`, rebuilt every day at 04:23 UTC by the
**Stadium events** workflow of the `jorgelillo7.github.io` repo (`scripts/stadium_events.py`, tests in
`scripts/test_stadium_events.py`). It reads:

| Source | Gives |
|---|---|
| `https://www.riyadhairmetropolitano.com/` | every event at the stadium: title, days ("5 O 6" = one of them, "a \| b \| c" = all), category |
| `https://www.atleticodemadrid.com/calendario-completo-primer-equipo/` | home matches: competition, kick-off, and the day once LaLiga fixes it |

Format (version 1): `{"version": 1, "sources": [...], "events": [{"id", "title", "kind":
"match|final|concert", "level": "busy|max", "days": ["2026-12-05", "2026-12-06"], "either": true,
"time": "21:00" | null, "competition", "url"}]}`. The app ignores unknown fields and falls back to
defaults for unknown values, so the feed can grow. The app refuses a file whose `version` is newer than
the one it reads (`EventFeed.SUPPORTED_VERSION`) and keeps its last copy, so a change that renames or
removes a field raises `version` and needs a new file next to this one for the old apps, kept until
they are gone. The app cuts what it reads to 200 events, 31 days each
(`EventFeed.MAX_*`).

If the workflow fails, a source page changed: fix the reader there, run its tests, and the next run
publishes again. Meanwhile the last good file stays published and the apps keep their last copy.

## Release

On Play since 1.0 (2026-11). Releases go through the Release workflow (`-f app=stadium-events`,
`release-android-app` skill and [docs/publishing-on-google-play.md](../../docs/publishing-on-google-play.md)).

Play Console answers:

| Question | Answer |
|---|---|
| Category | App · Maps & navigation (or Lifestyle) |
| Data safety | **No data collected, no data shared.** The app downloads a public file; no account, no location, no analytics |
| Permissions | INTERNET (the events file), POST_NOTIFICATIONS (the reminders); WorkManager adds ACCESS_NETWORK_STATE, RECEIVE_BOOT_COMPLETED, WAKE_LOCK and FOREGROUND_SERVICE (its own service, not used to show anything), like Christmas Countdown |
| Ads | No |
| Target audience | 18+ |
| Privacy policy | `https://jorgelillo7.github.io/privacy/stadium-events/` |
