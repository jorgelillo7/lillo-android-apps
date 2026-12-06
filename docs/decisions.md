# Decisions

The choices that shape this repo, one line each: what we decided and why. The reasoning in full
lives in the PR. Add a line when a decision is taken; change it when it is reversed, don't delete it.

## Code and architecture

| Decision | Why | Since |
|---|---|---|
| Business rules in pure Kotlin `domain` modules (no `android.*`) | Fast JVM tests, rules kept apart from the UI | 2026-10 |
| The apps stay in this Gradle repo; no move into the lillorepo Bazel monorepo | Discarded by the owner; the Gradle build and the Play publishing loop serve the apps as they are | 2026-11 |
| **Reuse first: the second copy goes to `core`** in the same change | "Move it once a second app needs it" never triggered: two clean-ups found ~10 duplicated pieces | #49 |
| App-module composables are `internal`; `core` is the public API | Tighter visibility; the Compose rules' "every public composable takes a modifier" then applies to the reusable library | #62 |
| Immutable UI state in `StateFlow`, collected with `collectAsStateWithLifecycle` | A mutable domain object Compose couldn't observe left the impostor game stuck | #48 |
| Type-safe navigation (`@Serializable` routes), never route strings | Compile-checked arguments; no magic ids like `"new"` / `"copy-of-…"` | #61 |
| Colours come from the app's Material 3 `ColorScheme` roles | Set once per app, used by core components and by Material dialogs/fields alike | #59 |
| Text contrast meets WCAG AA (4.5:1), enforced by the tests | Live apps had white on light gradients (down to 1.8:1) and an invisible hint | #60 |
| Short screens (< 480 dp tall) get compact layouts; `LilloPage(sideActionsWhenShort)` puts actions beside the content | Landscape phones and handhelds (AYN Thor) lost results, Spin and the card below the fold | #47, #55 |
| A stored document the app can no longer read is moved to an `unreadable.N` key in the same edit, never overwritten (`JsonStore`); each app pins its released format in a `StoredStateTest` | Falling back to the default and saving over it would silently wipe a user's data after any non-additive model change | 2026-11 |
| Share links and downloaded feeds are untrusted input: `ShareLink` refuses codes over 32,000 chars or inflating past 256 KB, and each app validates what a link holds (sizes, texts, references) before storing it; an imported pack gets a new id; a poll's code travels in the fragment | A crafted link must not crash an app, overwrite data or reach a server log; the limits sit far above anything the apps create | 2026-11 |
| No DI framework: app singletons on the `Application`, `viewModelFactory` | Six small apps; Hilt would cost more than it saves | 2026-10 |
| No crash reporting SDK | Privacy: Play Console vitals cover crashes and ANRs | 2026-10 |
| Putt Dash's ball is our own fixed-step simulation in GDScript (`engine/minigolf/sim/`), not the engine's 3D physics; its engine profile keeps 3D physics out | Measured on Godot 4.7.2 (`engine/minigolf/tools/physics_spike.gd`): Jolt hopped the ball 2.1 m/s off the seam between two floor boxes at 6 m/s and stopped it short (Godot Physics 0.2 m/s; both clean on one merged box), and Godot Physics rests the ball 1 mm sunk with 0.04 m/s jitter; both repeat a shot bit for bit in an isolated world, and both run 10x faster than real time with the same 1/60 s step (ticks per second and `time_scale` raised together), but only as frames of the main loop, so tests must wait on them. Our simulation has no seams by construction (a height field and walls from the hole's data), replays all 18 reference runs synchronously in well under a second, and leaves out Jolt's 3.1 MB of engine library (1.1 MB compressed). Godot Physics' size was not measured | 2026-12 |
| Putt Dash's race travels by link with no server: the code holds each hole's time and the ghost as a recorded path, and nothing is simulated again on the receiving phone | Determinism across phones is not promised by any engine; a recorded path and a time in ticks compare exactly. The honour system is enough among friends | 2026-12 |

## Testing

| Decision | Why | Since |
|---|---|---|
| Screenshot tests on the JVM (Roborazzi + Robolectric), upright and landscape, images committed | Catch layout breaks in seconds; they found four real landscape bugs in live apps | #54, #55 |
| Every screenshot test also runs Google's Accessibility Test Framework | Labels, touch targets and contrast checked on every screen, every PR | #58 |
| Disabled controls and emoji are exempt from the contrast check | WCAG exempts inactive controls; ATF measures emoji as if they were letters | #60 |
| A frozen clock and fixed dates in screenshot tests | Confetti, countdowns and "2 h ago" must look the same every run | #54 |
| Core's `@Preview` catalogue is its screenshot test (ComposablePreviewScanner) | One place to show and pin each component; it found unreadable colours in the previews themselves | #73 |
| ViewModel tests with Turbine; one whole-flow test per app through the real `MainActivity` on the JVM | The smoke test's journey in seconds on every PR; the first one found routes kotlinx.serialization couldn't reach | #67, #69 |
| Release smoke tests on an emulator, locally and in CI (one job per app, ATD image, required check) | R8 once stripped a class and crashed an app on start; only running the app catches that. ATD: the Google image crashed in CI | #63, #68 |
| One UI run on the emulator at a time | Two runs tap over each other and void the results | #56 |
| UI scripts tap by text or test tag (`scripts/ui_lib.py`), never coordinates | They survive layout, language and orientation changes | #48 |

## Tooling

| Decision | Why | Since |
|---|---|---|
| Community-standard tools, adopted natively (refactors welcome) | Custom glue is what rots; the repo should be a good example | 2026-10 |
| Convention plugins in `build-logic` + one version catalog | Each module only declares what is its own | 2026-10 |
| Gradle build cache, saved from master's CI runs; screenshot images are test inputs | Untouched modules come from the cache instead of rebuilding every PR; a changed image alone still re-runs its tests | #74 |
| Smoke runs only the apps a PR touches (all when shared code changes) | Six emulators for a one-app change was most of the CI time | #74 |
| Releases from a manual Release workflow (Gradle Play Publisher): upload to internal or production, promote, listing; production needs an approval | No Play Console visits after an app's first release, and nothing goes live without a click; keys stay in GitHub environments | #75 |
| Spotless + ktlint (Android Studio style) + Compose rules, 120 columns | One formatter, checked in CI; 120 keeps Compose call chains readable | #53, #62 |
| Renovate for dependency PRs, grouped (Kotlin, AGP, AndroidX, GitHub Actions), on Mondays | Weekly, reviewable updates; the chained groups are reviewed together | #53 |
| targetSdk raised as soon as the platform is stable, not when Play requires it (37 in 2026-11, required Aug 2027) | The behaviour changes land in one calm PR with the emulator at hand, not under a deadline; the local and CI emulators run that API |
| Gradle Play Publisher, listing in its own `app/src/main/play` layout | Publish from the terminal; a Gradle plugin, no Ruby | #51 |
| Installers only from official channels (Gradle plugin portal, Maven Central, PyPI) | Wrapper installers (`npx`, `curl \| bash`) are a supply-chain risk | 2026-10 |
| Games on a game engine live in `engine/`, Compose games stay in `apps/` | The folder says which tool builds it, not the genre: moving whos-lying, league-cards or slipper would rename modules, CI and docs for nothing users see; `engine/` survives a change of engine | 2026-11 |
| league-cards 2.0 is an engine game in `engine/league-cards/`, the same Play app; `apps/league-cards` is retired once 2.0 is live | Its redesign (a knockout of the league's eight with a shop and an arena) needs 3D squads; the owner chose Godot. It reverses, for this game only, the line above that Compose games stay in `apps/` | 2026-11 |
| league-cards' deck is public, with the managers' real nicknames and a curated set of their lines (`docs/plans/league-cards-2.0-deck.md`); the private deck is retired | The managers agreed, through the owner, to appear. One public deck removes the private-deck build step, its secret and its bundle check. Lines about anything outside the league stay out. Do not hide it again "for privacy": consent was asked and given | 2026-11 |
| Godot pinned in `scripts/godot.sh` (version + SHA-512 from the official release), GUT pinned in `scripts/engine-test.sh`, neither committed | Same rule as every other tool: official source, verified, reproducible in CI | 2026-11 |
| Godot 4 is the engine for the fake-ad games; Unity stays out | Spike S2 held 60 fps with about 850 units plus bullets on a real Android handheld; Godot is free, MIT, and its scenes and scripts are plain text a PR can review | 2026-11 |
| Backups copy only `files/datastore/` | Users' data travels to a new phone; WorkManager's database never does | #56 |
| MIT licence for the code (names, icons, store graphics: all rights reserved) | Same as lillorepo; free to reuse, but no clones with the apps' own branding | #66 |
| Share links and App Links on `jorgelillo7.github.io`, data in the fragment | Free static hosting, no server, nothing stored | 2026-10 |
| Every app on minSdk 24 (Christmas Countdown left 23) | WorkManager 2.12, navigation-compose and Play's automatic protection need it; phones on API 23 keep the version they have | 2026-10 |
| `LilloPage` pads for system bars and the display cutout; predictive back on from `:core:designsystem`'s manifest | One place for every app: landscape notches never cover content, the back gesture previews the screen behind on Android 13+ | 2026-10 |
| Two panes from 840dp wide (`isWideScreen()`), never on a short screen; window measured by hand like `isShortScreen()` | Material's expanded width class; a phone turned sideways is also wide but keeps its own landscape layout. Two helpers didn't justify the material3-adaptive dependency | 2026-10 |
| Baseline profiles: one `baselineprofile` module per app on a shared `:core:baselineprofile`, generated on the emulator by a script and committed; DEX layout from the startup profile | Startup and main journeys precompiled from the first launch (Play installs the profile with the app). Emulator timings show no gain on an Apple Silicon Mac: measure on a real phone | 2026-10 |
| Decorative motion honours the system's "Remove animations" (`animationsEnabled()`); screenshot tests switch it on | Accessibility for motion-sensitive users, and captures always show the final state without per-test clock juggling | 2026-10 |
| Dark themes: accents keep their full colour as fills (buttons, chips, edges, headers); as text they use a softer `<Accent>Text` tone; body text stays off-white around 15:1 | Saturated colours vibrate as small text on dark backgrounds and pure-white text halos on OLED (Material's dark theme guidance); fills are where colour shows off | 2026-10 |
| Every app gets a light and a dark look (`LilloTheme(light, dark)`), following the phone unless the user picks one in the About sheet; no dynamic colour | Night-indigo themes are the worst case in daylight, and the store promises the apps' colours: Material You would replace each app's identity with the wallpaper's | 2026-11 |
| One bundled display face, Figtree (OFL), for titles and big numbers; body stays the system face | The store graphics' heavy geometric voice (Avenir Next, not licensable for an app) shows up after install too; two static Latin weights cost ~55 KB | 2026-11 |
| App colours beyond Material's roles live in a `LilloPalette` provided by the theme (`LilloColors.current`) | Core components read the app's background, hero and brand themselves, so the per-app `Page`/`BigButton` wrappers can go | 2026-11 |
| The wrapper pins `distributionSha256Sum`; master's Gradle dependency graph is submitted to GitHub (`dependency-submission.yml`) | A swapped Gradle download fails instead of running; Dependabot alerts cover the apps' libraries, which GitHub cannot read from Gradle files | 2026-11 |
| Engine games export with a slim Godot built per game from its `engine-profile.py`, dropped into the official template APK of the same version | The stock engine is 24 of Summandos' 27 MB; leaving out what a game does not use saves a third. The APK path reuses the official template APK and the bundle path swaps the slim `.so` into the template's `.aar`, so the Java side stays identical; a game needing a module back flips one line | 2026-11 |
| An engine game's bundle is built and uploaded on the Mac (`scripts/engine-release.sh`); the Release workflow only promotes it and publishes its listing | The bundle carries models from bought packs, which never enter the public repo or CI, and the slim engine is compiled from Godot's source; promote, listing and the production approval stay one workflow for every app | 2026-11 |
| The workflows reach Google Play through Workload Identity Federation (GitHub OIDC → `play-publisher`), limited to this repository's `master`; no service account key in GitHub | A stored key works from any branch and never expires if it leaks; the OIDC exchange gives short-lived tokens only to master's runs | 2026-11 |
| Slipper's pixel art may be drafted with Gemini, then snapped to the grid and palette by `apps/slipper/tools/art/snap_sprite.py` and touched up in `sprites.txt`; the owner approved it as long as the result looks professional and clearly better designed | Hand-drawn 12×16 sprites cannot carry the faces and shading of the casual-game ads; drafting at ~44 px keeps pixel art (the game's identity, one sprite file for app, icon and store) while the snap step guarantees integer pixels and the shared palette | 2026-11 |
| El Gran Llorón's store shots keep the league's managers as they are in the game: caricatures with the friends' handles, not real faces, so no invented roster is needed for captures | The owner's call (December 2026): the drawings are caricatures made for the group, and the shots show the game as its players see it |
| El Gran Llorón 3.0 is a penalty shootout with cards (a tournament and two players on one phone), the same Play app; the 2.x auto-battler, its weekly jornada codes and the `/j/` link plugin leave the repo (history up to `league-cards/v18`) | The 2.x game asked for a dozen rules before any fun and played itself; the owner's brief is simple, fun and professional. A shootout is understood in seconds | 2026-12 |
| El Gran Llorón stays in Spanish only; the English listing says so | The owner's call (December 2026): a game for one Spanish league of friends does not earn a translation |
| Putt Dash's share code stays format 2 with cosmetics: the ball byte is colour + 16 × pattern | Format 2 already carried trail, flag and twist; packing the pattern into the ball byte keeps every plain ball's id, so 1.1 still reads plain codes and the `/g/` page needs no version branch. 1.1 refuses codes with a pattern, trail, flag or twist, which a version bump would not avoid | 2026-12 |
| Putt Dash's daily twists come from a shuffle of each block of eight days (four plain, each twist once), from 14 Dec 2026, redrawn until no twist repeats on the next day, no more than two twist days come in a row and the first twist is mirrored or night | A hash per day clumped: six plain days running and a twist missing for weeks. Independent blocks could still put the same twist on both sides of an edge, and the first twist friends met was the ice. The start gives 1.1 players time to update | 2026-12 |
| Putt Dash's mirrored, icy and small-cup times earn no medals nor course bests, and their results and shared messages show the twist instead of medals; night does count | A medal is a time on the hole as built; those twists change the hole or the ball, night only the picture. Showing medals the locker then ignores read as a bug. The day's table keeps the times, since everybody plays the same twist | 2026-12 |
| Putt Dash's cosmetics count only holes with bronze or better ("Medals on n holes", the cups); course unlocking keeps counting finished holes | The owner's call: the locker must agree with the result card, which shows no medal for a finish slower than bronze; opening the next course stays easy |
| A tied Putt Dash challenge offers "Reply", as a win does | The owner's call: a tie is worth answering; only a loss leads with "Again" |
| A Putt Dash link opened while a hole is being played waits until the player leaves play | Acting on it at once threw the round away with no way back; a link opened at start always acts |
