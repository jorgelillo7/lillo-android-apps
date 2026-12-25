<div align="center">

# 📱 Lillo Android Apps

**A home for small, polished Android apps — built with Kotlin, Jetpack Compose and shared building blocks, plus games made with Godot.**

![Kotlin](https://img.shields.io/badge/Kotlin-2.4-7F52FF?logo=kotlin&logoColor=white)
![Compose](https://img.shields.io/badge/Jetpack%20Compose-Material%203-4285F4?logo=jetpackcompose&logoColor=white)
![AGP](https://img.shields.io/badge/AGP-9.5-02303A?logo=gradle&logoColor=white)
![Target SDK, Compose apps](https://img.shields.io/badge/targetSdk%20(Compose)-37-3DDC84?logo=android&logoColor=white)
![Godot](https://img.shields.io/badge/Godot-4.7-478CBF?logo=godotengine&logoColor=white)
![Target SDK, Godot games](https://img.shields.io/badge/targetSdk%20(Godot)-36-3DDC84?logo=android&logoColor=white)
[![CI](https://github.com/jorgelillo7/lillo-android-apps/actions/workflows/ci.yml/badge.svg)](https://github.com/jorgelillo7/lillo-android-apps/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

</div>

---

## 🧩 Apps

| | App | Status | Folder |
|---|---|---|---|
| <img src="apps/christmas-countdown/store/play-icon-512.png" width="48" alt=""> | 🎄 [Is it Christmas yet? · Countdown](apps/christmas-countdown) | [On Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.christmascountdown) | `apps/christmas-countdown` |
| <img src="apps/decision-wheel/store/play-icon-512.png" width="48" alt=""> | 🎡 [What next? · Decision Wheel](apps/decision-wheel) | [On Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.decisionwheel) | `apps/decision-wheel` |
| <img src="apps/whos-lying/store/play-icon-512.png" width="48" alt=""> | 🕵️ [Who's lying? · Impostor game](apps/whos-lying) | [On Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.whoslying) | `apps/whos-lying` |
| <img src="apps/tournaments/store/play-icon-512.png" width="48" alt=""> | 👑 [Last one standing? · Tournaments](apps/tournaments) | [On Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.tournaments) | `apps/tournaments` |
| <img src="apps/slipper/store/play-icon-512.png" width="48" alt=""> | 🩴 [¿Te pilla la chancla? · Slipper runner](apps/slipper) | [On Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.slipper) | `apps/slipper` |
| <img src="apps/stadium-events/store/play-icon-512.png" width="48" alt=""> | 🏟️ [¿Hay jaleo? Metropolitano · Stadium events for the neighbours](apps/stadium-events) | [On Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.stadiumevents) | `apps/stadium-events` |
| <img src="apps/penultima/store/play-icon-512.png" width="48" alt=""> | 🍻 [La penúltima · Bar rounds with friends](apps/penultima) | [Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.penultima) · [web](https://penultima.jorgelillo.workers.dev) | `apps/penultima` |

## 🎮 Engine games

Games built on a game engine (Godot) live in [`engine/`](engine/README.md), next to the apps:

| | Game | Status | Folder |
|---|---|---|---|
| <img src="engine/summandos/store/play-icon-512.png" width="48" alt=""> | ➕ [Summandos · Maths squad shooter](engine/summandos) | [On Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.summandos) | `engine/summandos` |
| <img src="engine/league-cards/store/play-icon-512.png" width="48" alt=""> | 😭 [¿Quién llora esta jornada? · El Gran Llorón](engine/league-cards) | [On Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.leaguecards), a penalty shootout with cards | `engine/league-cards` |
| <img src="engine/minigolf/store/play-icon-512.png" width="48" alt=""> | ⛳ [¿Hoyo en uno? · Putt Dash, a minigolf race](engine/minigolf) | [On Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.minigolf) | `engine/minigolf` |
| <img src="engine/lillomon/assets/icons/main_192.png" width="48" alt=""> | 🐦 [Lillomon · A creature-collecting RPG in the Corredor del Henares](engine/lillomon) | [In open testing on Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.lillomon) | `engine/lillomon` |

## 🗂️ Repository layout

```
PENDING.md                         Open work, one line per item
engine/                            Games built on a game engine (Godot): shared addon in engine/core (README there)
openspec/                          What each app must keep doing: specs per app, change proposals (map: openspec/project.md)
docs/                              Runbook, Google Play guide, decisions, lessons learned (index: docs/README.md)
scripts/                           Shared scripts, indexed in scripts/README.md: env, emulator, UI driver, smoke / capture libs, store graphics, engine tools
branding/                          Developer-profile graphics for Google Play (drawn by lillorepo's site_share_images.py)
.claude/                           Claude Code notes, skills and hooks for this repo
.github/                           CI, release and smoke test workflows
.githooks/                         pre-commit: no bought asset files (git config core.hooksPath .githooks, once per clone)
build-logic/                       Gradle convention plugins: Android, Compose, screenshots, Robolectric, baseline profiles, publishing
gradle/libs.versions.toml          Single source of truth for every dependency version
core/
├── designsystem/                  Theme and Compose components every app uses (page, buttons, rows, about…)
├── platform/                      Android helpers without UI: JsonStore, sharing, links, backup rules
├── sharelink/                     Pure Kotlin: any value inside a share link
├── screenshot-testing/            What every screenshot test shares (capture, accessibility checks)
├── testing/                       What every unit test shares (main dispatcher rule, Turbine helpers)
├── reminders/                     Notifications and reminder jobs (WorkManager), with the R8 rule it needs
└── baselineprofile/               Baseline profile generator and startup Macrobenchmark every app builds on
apps/                              One folder per app (table above), with this layout (penultima, a wrapper of a web page, has only app/):
└── <app>/
    ├── app/                       :apps:<app>:app — Android app (UI, resources)
    │   ├── src/main/play/         Google Play listing and release notes (Gradle Play Publisher)
    │   └── src/test/screenshots/  Screenshot test images, reviewed like code
    ├── domain/                    :apps:<app>:domain — pure Kotlin business logic, unit tested
    ├── baselineprofile/           :apps:<app>:baselineprofile — the app's startup and main journeys, for its baseline profile
    ├── store/                     Raw screenshots and the 512 px icon the listing graphics come from
    ├── tools/                     App-specific scripts (icon, store graphics, captures, smoke test)
    ├── README.md                  What the app does and how it is built
    ├── DESIGN.md                  Its palette, type, icon and screens
    ├── OPERATIONS.md              Every command to run, test and release the app
    └── release-notes.md           Version history
```

### Principles

- **Each app is a self-contained folder** under `apps/`, with its own `app` and `domain` modules;
  each game, one under `engine/`, with its rules in `game/` and its drawing in `view/`.
- **Domain modules are pure Kotlin** (no `android.*`): fast to test.
- **Reuse first.** Before writing something, look in `core/`, `build-logic/`, `scripts/` and the
  other apps; the second copy of anything moves to `core` in the same change.
- **Configuration is written once** in `build-logic` convention plugins and the version catalog.
- **Community-standard tools**, adopted as they are meant to be used. The choices and their reasons:
  [docs/decisions.md](docs/decisions.md).

## 🛠️ How we work

Every change goes the same way, small enough to review in one sitting:

1. **A branch per change**, never straight to `master`.
2. **Locally, before the PR:**
   ```bash
   ./gradlew spotlessApply                 # format (ktlint + Compose rules)
   ./gradlew test verifyRoborazziDebug lintDebug
   ```
   Every Compose app has screenshot tests, a ViewModel test and a whole-flow test through its real
   `MainActivity`, all on the JVM (no emulator). A game runs `scripts/engine-test.sh engine/<game>`.
   A deliberate UI change re-records its screenshots (`./gradlew recordRoborazziDebug`); the new
   images go in the PR and are reviewed like code.
3. **A pull request**, checked by CI (all four required): **Lint** (format + Android lint),
   **Test** (unit, flow and screenshot tests with their accessibility checks), **Release** (R8
   build of every app, Play listing check) and **Smoke** (the release build of each app the PR
   touches, on an emulator; every app when shared code changes). A change under `engine/` also runs
   the games' tests. Gradle's build cache, saved from `master`, means untouched modules aren't rebuilt.
4. **Squash merge** when green. Dependency updates arrive the same way, as weekly Renovate PRs.
5. **Releases**: a PR with the version bump and the notes in every language (the
   `release-android-app` skill), then the **Release** workflow publishes it from `master`: to
   internal testing, on to open testing or production (which waits for an approval), store listing
   included. A game's bundle is uploaded from the Mac instead (`scripts/engine-release.sh`), since it
   can carry bought models that are not in the repo; the workflow promotes it and
   publishes its listing
   ([docs/publishing-on-google-play.md](docs/publishing-on-google-play.md#6-release)).

What every Compose app gets from the shared pieces: the same page and components, per-app language,
compact layouts for landscape and handhelds, readable width and two panes on tablets, edge-to-edge
and predictive back, screenshot, accessibility, ViewModel and flow tests, release smoke tests,
baseline profiles, phone and tablet store graphics, publishing from CI.

## 🚀 Building

Requirements: Android Studio 2026.2+ and the Android SDK platform 37.2. The apps run on Android 7.0
(API 24) or newer. See [docs/setup/toolchain.md](docs/setup/toolchain.md).

```bash
source scripts/env.sh                                      # Android Studio's JDK, adb, SDK paths

./gradlew test                                             # unit tests for every module
./gradlew :apps:christmas-countdown:app:installDebug       # run on a device or emulator
./gradlew :apps:christmas-countdown:app:bundleRelease      # Play Store bundle
```

A game needs only Godot, which the script downloads at the pinned version:

```bash
scripts/engine-assets.sh engine/summandos                  # its 3D models (only Summandos has any to fetch)
scripts/godot.sh --path engine/summandos                   # open it in the editor and press play
```

## ➕ Adding a new app

`scripts/new_app.py` generates a Compose app that builds and passes its tests, and registers it in
`settings.gradle.kts`; a game starts from the [`engine-game`](.claude/skills/engine-game/SKILL.md) skill.
Full recipe (modules, icon, privacy policy, store assets): [docs/adding-a-new-app.md](docs/adding-a-new-app.md).

## 📚 Docs

Start at [docs/README.md](docs/README.md): publishing checklist, decisions, toolchain notes, lessons learned.

## 🔐 Signing

Each app reads its release signing values from a git-ignored
`apps/<app>/keystore.properties` (an engine game, from `engine/<game>/keystore.properties`):

```properties
storeFile=/absolute/path/to/upload-key.jks
storePassword=...
keyAlias=...
keyPassword=...
```

## ⚖️ License

The code is [MIT](LICENSE), like [lillorepo](https://github.com/jorgelillo7/lillorepo): reuse it freely.
The apps' names, icons, store graphics and screenshots are not covered: all rights reserved.
