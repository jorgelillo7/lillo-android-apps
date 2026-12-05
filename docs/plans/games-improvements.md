# Games: improvements after the December 2026 listing audit

**Status (2026-12-02): done.** Shipped as summandos 1.3, league-cards 2.0.7, slipper 1.7 and whos-lying 1.14 (PRs #298–#301), each listing recaptured. Decided against: whos-lying avatars (players stay initials), an invented league-cards roster and an English league-cards UI (`docs/decisions.md`). Kept for the reasoning behind each change.

From an audit of slipper 1.6, whos-lying 1.12, league-cards 2.0.6 and summandos 1.2 (2026-12-01). The listing fixes it found are in PR #289 and the Summandos 1.2 release; what follows is for later sessions, ranked per game by impact on players and on store conversion.


Ranked per game by impact on players and on store conversion. Cost: **S** = up to half a day, **M** = one to two days, **L** = several days or needs new art/design. Items marked *(seen)* come from something observed in this audit; the rest are proposals to validate on a phone first.

## slipper ("¿Te pilla la chancla?", 1.6)

| # | Area | What to change | Where | Cost |
|---|---|---|---|---|
| 1 | Store listing | Bring the listing up to 1.6: description bullets for táper, TV remote, golden croquetas → Recetario → outfits; a power-ups shot and a Recetario shot; retake the three stumble shots (S1–S5 in Part 1). Highest return for the least work: the store still sells 1.0. | `apps/slipper/app/src/main/play/listings/*/full-description.txt`, `tools/capture_store_screenshots.sh`, `tools/generate_store_assets.py` | S |
| 2 | Art/UI | *(seen)* In portrait the run uses the bottom ~35% of the screen; the upper half is empty wallpaper with the HUD floating on it. Zoom the scene so the floor band is taller (bigger kid, grandma, slippers), or fill the upper wall with parallax furniture and move score pops there. Makes the game read better on the phone and in every screenshot. | `ui/game/GameScene.kt`, `ui/game/GameScreen.kt` | M |
| 3 | Capture reliability | *(seen)* Store shots depend on live runs and timing (`play_for 3`), which is why stumble frames keep slipping in. Add a debug/demo seed with scripted jumps (or a Roborazzi-style frozen world) so captures are deterministic per locale. | `tools/capture_store_screenshots.sh`, domain run seed | M |
| 4 | Retention | Golden croquetas, recipes and outfits are the long game, but the result screen (seen: "142 croquetas for the next slipper") only tracks slippers. Show the next recipe/outfit progress on the result too, and a "new today" dot on the Run of the day button until it is played. | `ui/over/GameOverScreen.kt`, `ui/home/HomeScreen.kt` | S |
| 5 | Onboarding | The only teaching is the "Tap to jump · hold to jump higher" strip (seen in tablet shot). First run: one slow scripted low slipper and one high one with the hint anchored to them, and name each power-up the first time it appears (the pops "¡Para luego!" exist; add what it does). | `ui/game/GameScreen.kt`, `strings.xml` | M |
| 6 | Tablet/landscape | *(seen)* On a tablet in landscape the home column scrolls and Play covers the slipper picker; outfits and Recetario are below the fold. Use `isWideScreen()` for two panes: scene left, pickers and Recetario right. | `ui/home/HomeScreen.kt` (uses only `isShortScreen()` today) | M |
| 7 | Social | Challenge by link exists; add the Run of the day result as a shareable picture (score, croquetas, date), the way League Cards shares its chronicle. A group chat is this game's only distribution channel. | `ui/over/GameOverScreen.kt`, `:core:platform` sharing | M |
| 8 | Accessibility | Check the timed power-up bars and the throw warning for colour-only signalling and add a non-colour cue (icon/shape); offer a reduced-flash option honouring "Remove animations" via `animationsEnabled()`. | `ui/game/GameScene.kt` | S |

## whos-lying ("¿Quién miente?", 1.12)

| # | Area | What to change | Where | Cost |
|---|---|---|---|---|
| 1 | Store listing | Show what sets it apart: a Modes sheet shot (Original/Mysterious/Chaos), the podium, and own packs with QR; drop one of the duplicate pack-grid shots; mention pack sharing in the description (W1–W3). The impostor category is crowded, and "3 modes, drawing, free" must be visible in the first three images. | `app/src/main/play/listings/*`, `tools/` capture + `generate_store_assets` | S |
| 2 | Store listing | Reorder the gallery: first image should be the role-reveal with the impostor portrait fully visible (seen: the portrait is mostly under the curtain, and the caption says "except the impostor" over a Civilian card). | capture script order and reveal timing | S |
| 3 | Onboarding | A 20-second sample round for a first-time host: three fake players, one reveal, one vote, straight from the home ("Try a demo round"). Groups decide in the first minute whether the host can explain it. | `ui/home`, reuse round screens with a canned `Game` | M |
| 4 | Retention | Packs are the content. Add seasonal packs on a calendar (Christmas now, summer exists) surfaced on the home with a "new" tag, and a "word of the day" free round. No server needed: packs ship in the app, dated. | `domain/.../WordPacks.kt`, home hero | M |
| 5 | Gameplay | Mysterious mode's Journalist guess and the similar-word hint are the depth; add an optional "impostor's last guess" in Original (voted-out impostor wins by naming the word), a rule most groups already play. | `domain/.../Game.kt`, result screen, specs in `openspec/` | M |
| 6 | Art/UI | *(seen)* Player badges are plain initials on gradient discs next to fully illustrated scenes. Let each player pick one of ~12 illustrated avatars in the same Gemini style; the vote grid and podium gain most. | `tools/art/illustrations.py`, `InitialAvatar`, setup screen | M |
| 7 | Tablet | *(seen)* The result card in landscape hides the impostor row behind Continue. Put the three facts side by side on wide screens (`sideActionsWhenShort` is already used elsewhere). | result screen | S |
| 8 | Size/perf | The art pass added about 1 MB of WebP; confirm the bundle delta with `scripts/verify-bundle.sh` and regenerate the baseline profile with the illustrated screens in the journey. | `apps/whos-lying/baselineprofile` | S |

## league-cards ("El Gran Llorón", 2.0.6; superseded by 3.0, the penalty game)

| # | Area | What to change | Where | Cost |
|---|---|---|---|---|
| 1 | Store listing | Recapture the whole gallery on 2.0.6 and add end-screen (podium + chronicle picture) and jornada shots; rewrite the description and notes for 2.0.4–2.0.6 (G1–G6). One script run plus text. | `engine/league-cards/tools/capture_store_screenshots.sh`, `tools/generate_store_assets.py`, `play/src/main/play/` | S |
| 2 | Store listing | Decide the en-US page: the game is Spanish-only with a Spanish title under English captions (G7). Either make en-US an honest Spanish-language page, or localise the game's UI strings (they sit in `main.gd` and `game/catalog.gd` as literals). The second opens the game beyond the league. | listing texts (S) or a `texts.gd` as Summandos has (L) | S / L |
| 3 | Privacy of the roster | *(seen)* Store shots show the friends' handles and caricatures. Add a `--roster=demo` with invented managers for captures, and consider letting any player rename the eight seats so the game works for other leagues. | `game/catalog.gd`, capture script; renaming seats is M | S / M |
| 4 | Onboarding | A tutorial flag exists (`main.gd:174`, `:265`, `:772`) and "Cómo ganar" is a text guide. The shop screen is dense (seen: five cards, sell, renew, type legend, chronicle line). Make the first tournament's first shop step-by-step: buy, fuse, then arena, each with one highlighted control. | `main.gd` shop build, `game/tournament.gd` | M |
| 5 | Readability | *(seen at store size)* Manager-plate text, the type chips and card subtitles are very small on a phone; the OPERATIONS note already says card text must stay sharp. Raise the minimum label size and cut the plates to name + hearts during the fight. | `main.gd` HUD builders, `view/` | M |
| 6 | Retention | The weekly jornada is the hook. Add a local reminder when a new jornada opens (the Compose apps have `:core:reminders`; the engine side has none) or, cheaper, a home badge "jornada nueva" plus the friends' pasted results on the home. | `main.gd` home; a notification needs an Android plugin (L), the badge is S | S / L |
| 7 | Gameplay | ¡VAMOS! is one tap per asalto; give the player one more decision inside the fight only if testers ask. First measure with `tools/balance.gd` whether Champions is reachable without the buyout-heavy line the 2.0.3–2.0.5 fixes kept correcting. | `tools/balance.gd`, `tools/matchups.gd` | M |
| 8 | Size/perf | The bundle carries bought models and is uploaded from the Mac. Check the APK against the slim-engine profile (`engine-profile.py`) and the phone-screenshot PNGs (each 0.6–1.8 MB in the repo, 26 files): convert store sources to lossless-optimised PNG. | `engine-profile.py`, `store/` | S |

## summandos ("Sumandos", branch `summandos-polish`)

| # | Area | What to change | Where | Cost |
|---|---|---|---|---|
| 1 | Release hygiene | Before the upload: bump `version/code` and `version/name`, add the `release-notes.md` row, rewrite both `default.txt` notes, merge #287 so the new icon reaches master's listing (M3–M5). | `engine/summandos/export_presets.cfg`, `project.godot`, `release-notes.md`, `play/src/main/play/release-notes/` | S |
| 2 | Store listing | Recapture with rules: a boss must be in the boss shot, one shot of Alanegra, one of Endless, one caption per shot with no repeats, "crossbowmen" in English (M1, M2, M6–M8). Order: key-art menu, gates, boss, crowd battle, dragon, Legend, levels, night. | `tools/capture_store_screenshots.sh`, `tools/generate_store_assets.py` | S |
| 3 | Art/UI | *(seen in the new raw capture)* The squad is still a cluster of dark-green hooded backs with the bottom third of the screen empty sand, while the key art promises chunky faced crossbowmen. Pull the camera lower/closer for small squads and scale it out as the count grows, so 6 soldiers fill the frame as 500 do. | `engine/summandos/main.gd` camera, `view/` | M |
| 4 | Art/UI | *(seen)* Menu mascots (teal crossbowman, purple brute) are flat single-colour models under a fully painted key art, and they are the old look. Give them the two-tone outlined treatment the branch gave the leader, or remove them on phones. | `main.gd` menu, `engine/core/addons/lillo_core/render/team.gdshader` | S |
| 5 | Onboarding | Level 1 of Recruit should teach the two verbs separately: one gate pair with an obvious answer and a finger hint, then one wave to stand in front of. "How to play" (the ? button) is text behind a tap. | `game/level.gd` (a fixed first level), `main.gd` hint overlay | M |
| 6 | Retention | After the 100 levels and Endless there is nothing daily. Add a daily level from the date seed (the generator already runs on a worker thread) with its own star, and show the Endless record on the level-complete card, not only under the menu button. | `game/level.gd`, `main.gd` | M |
| 7 | Gameplay feel | Gate choice has no feedback beyond the number changing. Add a short count-up, a colour flash for gain/loss and a haptic tick (no vibrate call found in `main.gd`/`view/`); honour a "less motion" setting. | `main.gd`, `lillo_core/ui/fx.gd` | S |
| 8 | Size/perf | 1.0 shipped a 19 MB slim APK; the branch adds `Dragon.glb` and its atlas, key art and a 250 KB icon. Re-run the size check and the `slim-engine` profile check before the upload, and test the dragon fight frame time on the low-end phone. | `engine/summandos/engine-profile.py`, `scripts/engine-export.sh` | S |
| 9 | Accessibility | Squad colours are checked for colour blindness; gates in Recruit are "coloured" by good/bad. Confirm gate meaning never rests on colour alone (Captain's all-gold gates already avoid it) and that far gate signs meet a minimum size on small phones. | `game/palette.gd`, gate sign drawing | S |

## Across the four

1. **Listings lag releases.** Three of four galleries or descriptions are behind the shipped version. Add a line to the `release-android-app` and `engine-game` skills: a release that changes a screen shown in the store recaptures it, and the description gets a bullet for each release-note headline. A `scripts/check_listing.py` could fail CI when `release-notes/default.txt` changed and `full-description.txt` is older than N releases, or when a store image predates the last commit touching the app's UI/art folder. (M)
2. **Deterministic captures** for the two Compose games (slipper's live runs) as the engine games already have with `--demo --seed`. (M)
3. **One caption, one claim, and the claim is in the picture**: three findings (S4, M2, W5) are captions the frame does not show. Make it a review step when generating store assets. (S)
