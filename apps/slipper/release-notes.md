# ¿Te pilla la chancla? — Release notes

Newest first. User-facing notes per language are in
`app/src/main/play/release-notes/<locale>/default.txt` (the current version's).

| versionCode | Version | Date | Notes |
|---|---|---|---|
| 10 | 1.7.2 | 2026-12-06 | Turning the phone during a challenge run, on its result or in the Recetario no longer goes back to the home (a link goes home once, when it arrives); a challenge link's version must be 1 to 1000; the slipper and outfit pickers and the "unlocked" rows share one composable each. Game version unchanged (3) |
| 9 | 1.7.1 | 2026-12-05 | Baseline profiles regenerated against the current code, so the app starts sooner and its first screens run smoother; nothing else changes for users |
| 8 | 1.7 | 2026-12-01, production | Closer upright camera and a second parallax row on the upper wall; run of the day shared as a picture (core `shareImage`) with its link; "not played today" tag on the run of the day; first-run lesson (a slow low slipper, then a slow high one, with hints; no challenge from it) and each power-up explained once (`powersSeen`); two panes on wide screens; power-up icons, outlined bars and a direction arrow on the throw warning, no flashing with animations off; debug demo with scripted jumps for deterministic store captures. Game version unchanged (3) |
| 7 | 1.6 | 2026-11-30 (production upload through the Release workflow) | Game version 3 (runs change): tupper power-up (eats nearby croquetas without angering her), TV remote (grandma watches her soap opera, throws nothing), golden croquetas with 12 recipes in the Recetario and three kid outfits, anger that cools, timed power-up bars, power-ups at varied places and heights, brief challenge banner, challenge ties |
| 6 | 1.5 | 2026-11-25 (production upload through the Release workflow) | Slipper picker as a selectable group (radio buttons for TalkBack); the sound button announced as a switch; compileSdk 37.2, Compose BOM 2026.11, Lifecycle 2.11.1; baseline profile |
| 5 | 1.4 | 2026-11-15 (production upload through the Release workflow; waits for the approval in GitHub, then Google's review) | About opens expanded and scrolls (core LilloSheet): the language button and everything below it reachable in landscape and on handhelds; baseline profile |
| 4 | 1.3 | 2026-11-14 (production upload through the Release workflow; waits for the approval in GitHub, then Google's review) | Light and dark looks (grandma's house by day and by night); About behind the info icon and reachable in landscape (core); baseline profile, new store screenshots |
| 3 | 1.2 | 2026-11-13 (production) | A run survives rotation and pauses when the app loses focus; challenge links validated; stored data set aside, never overwritten, when unreadable; targetSdk 37; baseline profile |
| 2 | 1.1 | 2026-11-03 (production) | Wear an unlocked slipper from the result screen; smaller home scene on short screens so the picker shows (a tester on a handheld); spring press; baseline profile |
| 1 | 1.0 | 2026-10-31 (first release, production, approved 2026-11-01) | The run (jump, hold, slippers low and high, croquetas, anger), warnings before each throw, near misses, croqueta combos, sandwich and skates, the cat and toy bricks, run of the day, slipper skins, sounds and haptics, challenge by link, pixel art |
