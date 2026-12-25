<div align="center">

<img src="store/play-icon-512.png" width="112" alt="La penúltima icon" />

# 🍻 La penúltima

**Rondas de bar** — the rounds of a table of friends at a bar: what each one orders, who pays, and the bill.

[On Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.penultima).

</div>

The Android app of [La penúltima](https://penultima.jorgelillo.workers.dev). **The page and its
server live in another repository**: lillorepo,
[`packages/penultima`](https://github.com/jorgelillo7/lillorepo/tree/master/packages/penultima)
(what it does, its design, its tests, how it is deployed). This folder is only the wrapper that
puts that page on a phone as an app. The page is in Spanish.

<p align="center">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/01.png" width="180" alt="Calling a round">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/02.png" width="180" alt="Choosing a drink">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/03.png" width="180" alt="The order for the bar">
</p>

## ✨ What the app adds to the page

- 📱 **The page full screen**, from an icon, with its own splash and the system bars in its colours
- 🔗 **Table links open in the app**: `https://penultima.jorgelillo.workers.dev/m/…` (verified App Links)
- 🔔 **"¡Otra ronda!" notifications as the app's own**: its name and icon, its permission prompt, a
  "Rondas" channel in the phone's settings; tapping one opens the table in the app
- 📴 **A notice instead of a blank screen** with no connection (it goes on by itself when the
  connection is back) or with no browser able to show the page

## 🏗️ How it is built

A [Trusted Web Activity](https://developer.chrome.com/docs/android/trusted-web-activity): the
phone's browser (Chrome, or another one with the feature) draws the page without its address bar,
because the page and the app name each other (`asset_statements` here, `/.well-known/assetlinks.json`
there). Nothing of the page is copied into the app, so a change to the page needs no release.

| File (`app/src/main/kotlin/…/penultima/`) | What it does |
|---|---|
| `MainActivity` | The launcher on Google's `androidbrowserhelper`: which address to open, the notice when offline, what to do when no browser can show the page full screen |
| `WebPage` | The one rule the app has: a link opens that table only if it is `https://penultima.jorgelillo.workers.dev/m/<22 characters>`; anything else opens the start page |
| `Connection` | Whether the phone has a connection |
| `RoundsService` | The browser hands the page's notifications to it, so they are the app's: channel "Rondas" |
| `NoticeActivity`, `ui/NoticeScreen` | The two notices (no connection, no browser), in Compose on the shared design system |

One Gradle module, `app`. It has no `domain` module (no rules beyond `WebPage`), no stored state and
no baseline profile (its start-up is the browser's); `docs/decisions.md` has the reasons.

## 📦 Run it

```bash
source scripts/env.sh
./gradlew :apps:penultima:app:installDebug   # on a phone or an emulator, from the repo root
```

Every other command (tests, store graphics, release): [OPERATIONS.md](OPERATIONS.md). Look:
[DESIGN.md](DESIGN.md). Version history: [release-notes.md](release-notes.md).

Privacy policy: https://jorgelillo7.github.io/privacy/penultima/
