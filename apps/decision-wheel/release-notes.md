# What next? (decision wheel) — Release notes

Newest first. User-facing notes per language are in
`app/src/main/play/release-notes/<locale>/default.txt` (the current version's).

| versionCode | Version | Date | Notes |
|---|---|---|---|
| 12 | 1.9.2 | 2026-12-06 | Fixes from the review: the result card goes whenever the slices move outside a spin (a slow drag, cleared vetoes, options edited away, cleared history), so "Let's go!" never records an option the pointer is not on; History locked mid-spin; Save keeps an option still typed in the field; Spin and Let's go! are core LilloBigButton (the result's buttons stacked); the first spin ticks from the start; shortcut labels never split a character and a name the launcher refuses no longer stops the app |
| 11 | 1.9.1 | 2026-12-05 | Baseline profiles regenerated against the current code, so the app starts sooner and its first screens run smoother; nothing else changes for users |
| 10 | 1.9 | 2026-12-01, production | New launcher and store icon drawn as art (a glossy prize wheel on raspberry-to-grape, tools/art/illustrations.py, every size by tools/generate_icon.py, hand-drawn themed glyph); the wheel drawn as a game-show wheel (golden rim of bulbs, shadow, gloss, golden hub and pointer); the last-decision card shows a dart in the bullseye or two dice (WebP) instead of its emoji; the About sheet shows the icon on raspberry |
| 9 | 1.8 | 2026-11-25 (production upload through the Release workflow) | History sheet on core LilloSheet: opens full height and scrolls (no nested list); compileSdk 37.2, Compose BOM 2026.11, Lifecycle 2.11.1; baseline profile |
| 8 | 1.7 | 2026-11-15 (production upload through the Release workflow; waits for the approval in GitHub, then Google's review) | About opens expanded and scrolls (core LilloSheet): every row reachable in landscape and on handhelds; baseline profile |
| 7 | 1.6 | 2026-11-14 (production upload through the Release workflow; waits for the approval in GitHub, then Google's review) | Icon and store graphics on the dark look's wine (the old indigo icon no longer matched); confetti honours Remove animations; baseline profile |
| 6 | 1.5 | 2026-11-13 (production) | Light and dark looks (sunset by day and by night, Appearance in About); the last decision large under the wheels, else a compact line under the title; a spin survives rotation; stored wheels set aside, never overwritten, when unreadable; targetSdk 37; baseline profile, new store screenshots |
| 5 | 1.4 | 2026-11-03 (production) | Spring press and haptic tick; floating hero emoji; baseline profile |
| 4 | 1.3 | 2026-10-31 (production) | New palette from seed #6A3DE8 (Vibrant): deep violet surfaces; favourite edge; softer accents as text; baseline profile, new store screenshots |
| 3 | 1.2 | 2026-10-30 (production) | Home summary header (LilloSummaryHero): wheels and decisions, last decision, most picked; "New wheel" in the title row on short screens (the floating button covered a star); readable width on tablets; baseline profile |
| 2 | 1.1 | 2026-10-22 (production, from CI, with the new listing) | Favourite wheels first, launcher shortcuts to favourite / recent wheels, restore example wheels; landscape / handheld wheel screen (wheel beside the controls); per-app language; shared core code |
| 1 | 1.0 | 2026-10 (production) | First version: weighted wheel with friction spin, avoid repeats, vetoes, history, presets |
