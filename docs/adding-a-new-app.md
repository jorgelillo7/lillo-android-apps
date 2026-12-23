# Adding a new app

What a new app needs in this repo and outside it, for each kind of app. The process (idea,
competitors, design, name) is in the `new-android-app` skill for a Compose app and the
`engine-game` skill for a game (a web wrapper has its own short section below); this page is the list of files and registrations they both end
on. `scripts/check_registrations.py` (CI's Lint job) fails while any registration below is
missing, so a forgotten one shows up in the PR, not on release day.

A Compose app starts from the generator; an engine game from the `engine-game` skill. Read a live
app for whatever the generator does not write, never an inline example here: the live one compiles
and is up to date.

| Kind | Folder | Reference to read | Why that one |
|---|---|---|---|
| Kotlin + Compose app | `apps/<app>/` | `apps/decision-wheel/` | The smallest app with every standard piece: `JsonStore`, the About sheet, a ViewModel test, a flow test, screenshots, baseline profile |
| … with reminders or a widget | `apps/<app>/` | `apps/stadium-events/` | `:core:reminders`, a Glance widget, a WorkManager test application |
| … with share links | `apps/<app>/` | `apps/tournaments/` | `:core:sharelink`, App Link intake (`onSharedText`), `LilloShareLink`, `LilloPasteLinkDialog` |
| Godot engine game | `engine/<game>/` | `engine/minigolf/` | The newest game: the `play/` module, an Android export plugin, store captures |
| Web wrapper (a Trusted Web Activity) | `apps/<app>/` | `apps/penultima/` | The only one: a page that lives elsewhere, shown full screen by the phone's browser |

## Kotlin + Compose app

### Start with the generator

```bash
python3 scripts/new_app.py <folder> --package com.jorgelillo.<id> --title "<Play title>"
```

It writes `apps/<folder>/` and `openspec/specs/<folder>/` from `scripts/templates/compose-app/`,
adds the three includes to `settings.gradle.kts` and the app to the Release workflow's choices,
and runs `scripts/check_registrations.py` to print the rows it cannot write for you (the README
rows, `docs/README.md`, `CLAUDE.md`, `openspec/project.md`). The package never changes once the
app is on Play; the title is at most 30 characters.

What it generates builds and passes its tests as it stands. CI's New app workflow generates a throwaway app and runs its tests, lint and release
build whenever `core/`, `build-logic/`, the catalogue or the templates change, so the generator
never lags behind them. Change what new apps start with in `scripts/templates/compose-app/`, never
by copying an app.

Left to you after it runs, in this order:

1. The app's own rules, screens, strings (both languages) and palette (`DESIGN.md` first).
2. The listing texts (the generated ones say `TODO`), the icon (`tools/generate_icon.py` and
   `tools/art/`; the generated one is a placeholder) and the store graphics.
3. `./gradlew :apps:<app>:app:recordRoborazziDebug`, and review the images.
4. `scripts/generate-baseline-profiles.sh <app>`.
5. The registrations the generator printed, and the ones under "Not checked, by hand".

### Files

Each is the reference app's file with the names changed; what is the app's own goes in it from the
start. Package `com.jorgelillo.<name>`, chosen once (it never changes). The generator writes every
file except `tools/capture_store_screenshots.sh`, `tools/generate_store_assets.py`,
`tools/art/` and `tools/generate_icon.py`, which need the app's art; its launcher icon is a
placeholder.

| Path under `apps/<app>/` | What it holds |
|---|---|
| `domain/build.gradle.kts` | `jorgelillo.jvm.library` plus `kotlin.test`: the rules, pure Kotlin |
| `app/build.gradle.kts` | The convention plugins (`jorgelillo.android.application`, `.compose`, `.screenshots`; `kotlin.serialization` when state is stored), namespace, `applicationId`, `versionCode` 1, the core modules and AndroidX libraries the app uses. Signing, R8, SDK levels, `localeConfig`, Play Publisher and the baseline profile hook come from the plugins |
| `app/proguard-rules.pro` | The app's own keep rules (often none beyond the header) |
| `app/src/main/AndroidManifest.xml` | Application, `MainActivity`, the app's intent filters |
| `app/src/main/res/resources.properties` | `unqualifiedResLocale=en-US`, read by the language list |
| `app/src/main/res/values{,-es}/strings.xml` | Every string in English and Spanish, plurals included |
| `app/src/main/res/values/themes.xml`, `values{,-night}/colors.xml` | The splash theme and launcher background |
| `app/src/main/kotlin/…/<Name>Application.kt` | App-wide singletons (no DI framework) |
| `app/src/main/kotlin/…/MainActivity.kt` | `installLilloWindow`, then `setLilloContent(Light, Dark) { … }` |
| `app/src/main/kotlin/…/data/StateRepository.kt` | The app's `JsonStore` |
| `app/src/main/kotlin/…/ui/theme/` | Two `LilloStyle`s (a `ColorScheme` plus a `LilloPalette`), from `DESIGN.md` |
| `app/src/main/kotlin/…/ui/about/AboutSheet.kt` | `LilloAboutSheet` with the app's privacy page |
| `app/src/test/…` | `StoredStateTest`, the ViewModel test, a `*FlowTest` through `MainActivity`, screenshot tests upright and `+land` |
| `baselineprofile/build.gradle.kts`, `…/Profiles.kt` | `jorgelillo.android.baselineprofile`; `BaselineProfile : AppBaselineProfile()` (its `journeys()` by test tag) and `StartupBenchmark : AppStartupBenchmark()` |
| `app/src/main/play/listings/{en-US,es-ES}/` | `title.txt` (≤30), `short-description.txt` (≤80), `full-description.txt`, then the graphics |
| `app/src/main/play/release-notes/{en-US,es-ES}/default.txt` | The first version's notes |
| `tools/smoke_test.sh` | `smoke_start <app> <package>`, the steps with `tap`/`shot` by test tag, `smoke_finish` (`scripts/smoke_lib.sh`); CI's Smoke workflow finds it on its own |
| `tools/capture_store_screenshots.sh` | The capture steps on `scripts/capture_lib.sh`, with three `shot_folded` (Play asks for one per foldable shape) |
| `tools/generate_store_assets.py` | Only the app's `STYLE` and `LOCALES`; the drawing is `scripts/store_assets.py` |
| `tools/art/illustrations.py`, `tools/art/prompts/` | The icon art (Gemini, `scripts/art_lib.py`) |
| `tools/generate_icon.py` | The gradient, art box and monochrome glyph on `scripts/icon_lib.py` |
| `README.md`, `OPERATIONS.md`, `DESIGN.md`, `release-notes.md` | What it is; exact commands; its two looks on `docs/design.md`; the version history |

Before writing a composable or helper, look in `core/` and the other apps; a second copy goes to
core in the same change (CLAUDE.md, "Reuse first"). A core component needs a `@Preview` in
`core/designsystem/.../Catalogue.kt`, which is its screenshot test.

Notes that still hold:
- Apps get `minSdk` 24 (`appMinSdk` in the catalogue). Raising it for an app with users drops the
  phones below it: check how many first.
- Give buttons a `testTag`: some Compose components don't expose their text to UI Automator.
  `setLilloContent` exposes the tags on the root; only dialogs and sheets need
  `TestTagsAsResourceIds` of their own.
- `keystore.properties` comes from `scripts/new-upload-key.sh <app>` (run by the owner; see
  [signing.md](signing.md)). Without it the release build is signed with the debug key, so it can
  be smoke tested before the app has its key.

## Godot engine game

The `engine-game` skill's "Starting a new game" has the steps. The files the check asks for:
`project.godot`, `export_presets.cfg` (its presence makes the folder a game), `README.md`,
`OPERATIONS.md`, `DESIGN.md`, `release-notes.md`, `tools/smoke_test.sh`, and the thin `play/`
module (`play/build.gradle.kts` on `jorgelillo.engine.play`, listings and release notes under
`play/src/main/play/`). CI's Engine workflow finds the project's tests on its own.

## Web wrapper

For a web page that already works on a phone and lives elsewhere, when all the app adds is an
icon, its links and its notifications. There is no generator: copy `apps/penultima/` and change
the names. What makes the folder a wrapper for the check is `app/src/main/res/values/web_page.xml`
(the page's address and the `asset_statements` that name it).

- One module, `app`: no `domain` (the only rule is which addresses it opens), no stored state, no
  About sheet, no baseline profile. A wrapper that grows rules of its own becomes a Compose app.
- The page must name the app back in its `/.well-known/assetlinks.json`, with the fingerprint of
  Play's app signing key; until then it shows as a browser tab (`apps/penultima/OPERATIONS.md`).
- Tests: the addresses it opens, the launch and its fallbacks (Robolectric), the notices'
  screenshots, and a smoke test that passes with and without a browser (CI's image has none).
- The icon, splash and store screenshots come from the page itself, not from Gemini.
- Its privacy page says what the page's server stores, and so does Play's Data safety form.

## Registrations (every kind)

Checked by `scripts/check_registrations.py`:

- `settings.gradle.kts`: an `include` for each Gradle module (`:apps:<app>:app`, `:domain`,
  `:baselineprofile`; a game's `:engine:<game>:play`; a web wrapper's `:apps:<app>:app` alone).
- `.github/workflows/release.yml`: the app in the `app` input's `options`.
- `README.md`: a row naming `` `apps/<app>` `` or `` `engine/<game>` ``.
- `docs/README.md`: a row linking into the app's folder (its `OPERATIONS.md`).
- `CLAUDE.md`: the app in "Apps today", as `` `<app>` ``.
- `openspec/project.md`: a row `` | `<app>` ``, and its specs in `openspec/specs/<app>/`.

Not checked, by hand:

- `PENDING.md`: a line per open item while the app has any.
- The privacy page `privacy/<app>/index.html` in `jorgelillo7/jorgelillo7.github.io`, and the app
  on that site's home page; the About sheet links to it.
- An App Link path, if the app has one: its folder on that site and in `assetlinks.json`
  (`scripts/check_app_links.py` checks the path shape).
- Play Console, once and by hand (the API cannot): create the app and its App content
  declarations. Then [publishing-on-google-play.md](publishing-on-google-play.md); the first
  production release goes with `-f draft=true`.

## A new kind of app

Another engine, or a third folder next to `apps/` and `engine/`, joins the same pipeline if it
provides the same seams:

| Seam | What the kind provides | Where it is wired |
|---|---|---|
| Discovery | A folder and a marker file | A `Kind` entry in `scripts/check_registrations.py` |
| Tests in CI | A test command per project | A workflow like `.github/workflows/engine.yml`, discovering projects by the marker |
| Smoke test | `tools/smoke_test.sh` on `scripts/smoke_lib.sh` | Run on the Mac before an upload, or in CI if it builds on Linux |
| Bundle and upload | A signed `.aab` | `release.yml` builds `apps/*` itself; a kind built elsewhere uploads with a script like `scripts/engine-release.sh`, and the workflow only promotes |
| Play listing | A thin Gradle module with Gradle Play Publisher's layout | A convention plugin like `jorgelillo.engine.play`, reading package and version from the kind's own files |
| Store graphics | Raw captures | `scripts/store_assets.py` frames them |
| Docs | A column in CLAUDE.md's "Two kinds of app" table, its skill | `.claude/CLAUDE.md` skill index |

Replacing Godot for one game changes that game's row in the check (its marker) and its
build and export scripts; signing, the Play module, the listing, the store graphics and the
Release workflow's promote stay as they are.
