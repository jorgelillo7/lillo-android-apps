# Busy day? Metropolitano (stadium events) — Release notes

Newest first. User-facing notes per language are in
`app/src/main/play/release-notes/<locale>/default.txt` (the current version's).

| versionCode | Version | Date | Notes |
|---|---|---|---|
| 9 | 1.6.1 | 2026-12-07 | A feed newer than the app reads is refused like a failed download, so the last good copy stays instead of showing wrong days. Compose BOM 2026.12.00 |
| 8 | 1.6 | 2026-12-06 | Fixes from the review: the widget has a dark look that follows the phone (deep answer colours, light text; on Android 11 and older text and background change together at the next update), and its light coral is a shade lighter for AA contrast; its "Today" gives way three hours after the event's start (none without a start time); a calm day says when reminders are off, with a button to the notification settings; "Try again" shows "Looking for events…" and is disabled while it downloads; the offline notice goes once the reminder job downloads; a tour's later nights stay listed when one is tomorrow; runs keep up to 31 days |
| 7 | 1.5.1 | 2026-12-05 | Baseline profiles regenerated against the current code, so the app starts sooner and its first screens run smoother; nothing else changes for users |
| 6 | 1.5 | 2026-12-01, production | New launcher and store icon drawn as art (a ringing amber bell with a generic floodlight on the house's dark blue, tools/art/illustrations.py, every size by tools/generate_icon.py, hand-drawn themed glyph); drawn pictures (WebP) beside the day line on the answer cards (busy, biggest days, quiet) and on the offline card; text sizes unchanged |
| 5 | 1.4 | 2026-11-25 (production upload through the Release workflow) | Back in the app on a new day: the answers move on (core LilloToday) and a stale feed is downloaded again; compileSdk 37.2, Compose BOM 2026.11, Lifecycle 2.11.1; baseline profile |
| 4 | 1.3 | 2026-11-15 (production upload through the Release workflow; waits for the approval in GitHub, then Google's review) | About opens expanded and scrolls (core LilloSheet); widget picker name and description say "Busy day?" (it answers today on event days); the test feed's Champions night is max; baseline profile |
| 3 | 1.2 | 2026-11-14 (production upload through the Release workflow; waits for the approval in GitHub, then Google's review) | Morning catch-up reminder (09:00, one job with two slots, remindedFor); Today answer on the screen and widget; weekday in the evening title; reminders arrive with the app's process dead; light and dark looks with Appearance in About; baseline profile, new store screenshots |
| 2 | 1.1 | 2026-11-13 (production) | Widget offered in the app (a button when the launcher accepts it, the way by hand always); store screenshot 05 shows the widget; a cancelled feed refresh is not read as offline; feed validated before it is stored; baseline profile |
| 1 | 1.0 | 2026-11-11 (production draft, with the listing) | First version: tomorrow's answer from the stadium's agenda and Atlético de Madrid's fixtures, the next three busy days, the reminder the evening before, home-screen widget |
