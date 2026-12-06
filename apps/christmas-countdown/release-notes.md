# Christmas Countdown — Release notes

Newest first. User-facing notes per language (as uploaded to Play) are in
`app/src/main/play/release-notes/<locale>/default.txt` (the current version's).

| versionCode | Version | Date | Notes |
|---|---|---|---|
| 17 | 4.12 | 2026-12-06 | On Christmas Eve the widget shows the hours left (rounded up) in time mode instead of "0 days to go"; the snow stays still with "Remove animations" on; the carol player runs on one thread, so a rotation while a carol is synthesised no longer shares its cache and playlist between two threads; the baseline profile walks the advent tab and the About sheet; the store listing mentions the reminders and no longer says sharing is by WhatsApp. Tests for the stored settings format, the share text, the widget text, the reminder job and the reminder card |
| 16 | 4.11.1 | 2026-12-05 | Baseline profiles regenerated against the current code, so the app starts sooner and its first screens run smoother; nothing else changes for users |
| 15 | 4.11 | 2026-12-01, production | New launcher and store icon drawn as art (a red bauble with a clock face on pine, tools/art/illustrations.py, every size by tools/generate_icon.py); drawn pictures (WebP, about 60 KB) above the countdown (the tree with gifts), the sleeps (the moon asleep) and on Christmas Day, and a gift box in the advent header, in core's LilloIllustration and LilloScreenHeader's new illustration slot; dropped on short screens |
| 14 | 4.10 | 2026-12-01 | Opened Advent doors keep their day number (deep pine by day, mint by night) with a small 🎁 in the corner, where locked doors show their lock: in a shuffled grid a door without its number could not be told apart; baseline profile |
| 13 | 4.9 | 2026-11-30 | The door-of-the-day reminder goes out at 14:00 instead of 18:00, so a reminder Android delays still arrives well before the day ends; an unknown reminder slot no longer breaks the reminder chain |
| 12 | 4.8 | 2026-11-25 (production upload through the Release workflow) | Advent moves on to a new day when the app comes back (core LilloToday), not only on a cold start; the song door's dialog scrolls; compileSdk 37.2, Compose BOM 2026.11, Lifecycle 2.11.1; baseline profile |
| 11 | 4.7 | 2026-11-15 (production upload through the Release workflow; waits for the approval in GitHub, then Google's review) | About opens expanded and scrolls (core LilloSheet): Appearance, language, rate and privacy reachable in landscape and on handhelds, also under the widget card; baseline profile |
| 10 | 4.6 | 2026-11-14 (production upload through the Release workflow; waits for the approval in GitHub, then Google's review) | Reminders arrive with the app's process dead (start-up no longer cancels the due job, core LilloSchedule.ensure); baseline profile |
| 9 | 4.5 | 2026-11-13 (production) | Light and dark looks (a snowy morning by day, the midnight sky by night, Appearance in About); the widget offered in About; targetSdk 37; baseline profile, new store screenshots |
| 8 | 4.4 | 2026-11-03 (production) | Spring press and haptic tick on buttons (core); baseline profile |
| 7 | 4.3 | 2026-10-31 (production) | Softer accents as text (GoldText), Neutral off-white body text; baseline profile, new store screenshots |
| 6 | 4.2 | 2026-10-26 (production) | minSdk 23 → 24 (Android 6 phones keep 4.1), WorkManager 2.12 and dependencies 2026-10, cutout-safe pages, predictive back |
| 5 | 4.1 | 2026-10-22 (production, from CI, with the new listing) | Renamed "¿Ya es Navidad? Cuenta atrás" / "Is it Christmas yet? Countdown"; advent calendar from a pool of 35 activities in three blocks (prepare / at home / together) picked per year by least use, 2–3 music days with official YouTube videos, share the opened door; reminders (1 month / 1 week left, Advent starts, the door of the day if still closed, Christmas Day) with WorkManager and the POST_NOTIFICATIONS permission; About sheet and app start from the shared core; per-app language (About sheet, system settings); landscape / handheld layouts for the countdown and the advent grid |
| 4 | 4.0 | Oct 2026 | 3 more carols in shuffled order, share text matches the mode, toolchain 2026 (AGP 9.4, Gradle 9.8, Kotlin 2.4) |
| 3 | 3.0 | Oct 2026 | Kotlin + Compose rewrite: advent, widget, carols, sleeps, new icon |
| 2 | 2.0 | Oct 2026 | Relaunch after the developer account was reactivated: API 36, countdown no longer stuck in 2021 |
| 1 | 1.0 | Sep 2021 | Original Java app |
