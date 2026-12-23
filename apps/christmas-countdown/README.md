<div align="center">

<img src="store/play-icon-512.png" width="112" alt="Christmas Countdown icon" />

# 🎄 Christmas Countdown

**Days, hours, minutes and seconds until Christmas — with an advent calendar, a home-screen widget and carols.**

[![Google Play](https://img.shields.io/badge/Google%20Play-Get%20it-414141?logo=googleplay&logoColor=white)](https://play.google.com/store/apps/details?id=com.jorgelillo.christmascountdown)

</div>

## ✨ Features

- ⏱️ **Live countdown** to the next Christmas, with real time left (daylight saving included)
- 🌙 **Sleeps mode** — count the nights left, the way kids do
- 🎁 **Advent calendar** — 24 doors, one unlocks each day of December; the layout is reshuffled every year (same for everyone within a year). Behind them, activities from a pool of 34 in three blocks (days 1–7 get the house ready, 8–16 at home, 17–23 get together), and Christmas Eve on the 24th; the activities are picked each year by least use so everything comes round, plus 2–3 music days that open the song on YouTube. Each opened door can be shared, and its plan ticked off ("9 of 24 plans done")
- 🏠 **Home-screen widget** built with Jetpack Glance: the days or sleeps left and, from 1 to 24 December, today's door while it is closed
- 🎶 **Carols** played by an on-device music-box synthesiser (no audio files shipped)
- ❄️ **Falling snow** drawn with Compose Canvas
- 📤 **Share** the countdown as a picture
- 🌍 English and Spanish · 🚫 no ads, no tracking, no data collected
- 🔔 **Reminders**: one month and one week before (25 Nov, 18 Dec at 10:00), the day the Advent calendar opens (1 Dec, 10:00), the door of the day if still closed (2–24 Dec, 14:00) and Christmas Day (25 Dec, 10:00). Local only (WorkManager), one channel per kind; asked for in context with a card, never at install, and turned on or tuned from About
- 📱 Sideways, a rail with the tabs and buttons leaves the whole countdown on screen
- 🌗 Two looks, day and night: Auto follows the phone, or pick Light or Dark in About → Appearance

## 🏗️ Architecture

| Module | What lives there |
|---|---|
| `domain` | Pure Kotlin: countdown and advent rules, carol scores, music-box synthesiser. Unit tested. |
| `app` | Compose UI (MVVM: `ViewModel` + `StateFlow`), DataStore settings, Glance widget, audio playback. |
| `:core:designsystem` | Shared theme (`LilloTheme`) and components used by several apps (About sheet, language, page…). `GlassCard` and `GradientBackground` are this app's own (`ui/Components.kt`). |

```
app/src/main/kotlin/com/jorgelillo/christmascountdown/
├── MainActivity.kt                 Splash screen, edge-to-edge, theme
├── ChristmasCountdownApplication   App-wide singletons (manual DI)
├── data/SettingsRepository         DataStore: sleeps mode, music, reminder card answered, opened doors and plans done per year
├── reminders/                      Season notifications, the reminder scheduler and its WorkManager worker
├── music/MusicBoxPlayer            Streams synthesised carols through AudioTrack
├── ui/                             ChristmasApp shell, countdown, advent and about screens
└── widget/CountdownWidget          Glance home-screen widget
```

## 🎨 Icon

All launcher and store icons are generated from the drawn art in `tools/art/icon.png` (redrawn by `tools/art/illustrations.py`):

```bash
# from the repo root
scripts/setup-python.sh   # once
.venv/bin/python apps/christmas-countdown/tools/generate_icon.py
```

## 📦 Publishing

Everything uploaded to the Play listing is tracked in [`app/src/main/play/`](app/src/main/play), in the
[Gradle Play Publisher](https://github.com/Triple-T/gradle-play-publisher) layout, and published
by CI's Release workflow (or the same `publishBundle` / `publishListing` tasks from the terminal):

```
app/src/main/play/listings/<en-US|es-ES>/
├── title.txt, short-description.txt, full-description.txt
└── graphics/                           icon/, feature-graphic/, phone-, tablet-
                                        and large-tablet-screenshots/
app/src/main/play/release-notes/<en-US|es-ES>/default.txt   this version's notes
store/raw/<locale>/, store/raw-tablet/  raw emulator screenshots used for the framed images
```

Regenerate the framed screenshots and feature graphic after new raw captures:

```bash
# from the repo root
.venv/bin/python apps/christmas-countdown/tools/generate_store_assets.py
```

See [OPERATIONS.md](OPERATIONS.md) for every command and signing details, [release-notes.md](release-notes.md) for the version history, and the
[publishing guide](../../docs/publishing-on-google-play.md).

Privacy policy: https://jorgelillo7.github.io/privacy/christmas-countdown/
