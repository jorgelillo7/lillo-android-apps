# 🩴 ¿Te pilla la chancla? · Will the slipper get you?

A one-finger runner in the spirit of Super Mario Run, with Temple Run's chaser: the kid runs through
the house (kitchen, hall, living room) jumping furniture and stealing croquetas, and the grandma runs
behind throwing slippers. Bumping into furniture or a slipper lets her close in; she catches you when
the gap closes. Tap to jump, hold to jump higher. The end screen
challenges a friend by link to the very same run. Pixel art, no ads, no account, no server.

[On Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.slipper). Plan and decisions: [docs/plans/slipper.md](../../docs/plans/slipper.md).

<p align="center">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/01.png" width="180" alt="Home">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/03.png" width="180" alt="The kitchen">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/04.png" width="180" alt="The hall">
</p>

## ✨ Features

- 🏃 One finger: tap to jump, hold to jump higher; the house is built ahead in chunks, so every run differs
- 🩴 Bumping into furniture or a slipper lets the grandma close in; she catches you when the gap closes
- 🥡 Power-ups: sandwich, skates, the tupper (eats nearby croquetas without angering her) and the TV remote (grandma watches her soap opera); rare golden croquetas unlock a 12-recipe Recetario, each told in grandma's words, and kid outfits
- 📅 The run of the day: the same house and slippers for everyone, today's best kept, a "not played today" tag, and the result shared as a picture with its link. The
  days in a row show from the second one
- 🧓 **Grandma's errands**: three a day, the same for everyone, each done in a single run for a golden croqueta
- 🩴 Croquetas eaten over all the runs unlock other slippers for her to throw
- 🏅 A record is shared as a picture too, with the challenge link
- 🎓 The first run ever teaches the two throws (a slow low slipper, then a slow high one), and each power-up says what it does the first time it is picked up
- 🔗 Challenge a friend by link to the very same run (`jorgelillo7.github.io/c/#…`)
- ⏸️ A run pauses when the app goes to the background and survives turning the phone; back pauses it first, and leaving it from there still counts its score
- 🌗 Two looks, grandma's house by day and by night: Auto follows the phone, or pick Light or Dark in About (ⓘ)
- 🌍 Spanish and English, switchable in About (Android 13+) · 🚫 no ads, no account, no server

## 🏗️ Architecture

- `domain/` (pure Kotlin): `Engine.step` moves the whole run by one fixed step (1/120 s) from a
  `World` and the finger's `Input`: the kid's run and jump (landing on furniture), the chase gap,
  the slippers. `House` builds the house ahead in chunks (furniture and croquetas from the seed and
  the chunk index), so a challenge link replays the same house and the same slippers. All the tuning numbers are in `GameConfig`.
  `Challenges` puts `{seed, score, version}` in a `jorgelillo7.github.io/c/#…` link (core `ShareLink`);
  a seed only replays the same run on the same `GameConfig.VERSION`. `Daily` gives the run of the
  day's seed, `Demo` the fixed runs of the store screenshots, `Errands` the day's three.
  `Sprites` parses the pixel art.
- `app/`: `GameScreen` runs the engine at its fixed rate on every frame (`withFrameNanos`) and
  `GameScene` draws a `World` on a `Canvas` with a camera that follows the kid: each room (wall,
  decoration, floor, ceiling), furniture, croquetas, the grandma and the slippers. `ChaseMeter`
  shows how close she is. Home, run, result and the Recetario are type-safe routes; the best score, totals, unlocks and
  settings live in a `JsonStore` (`data/Saved.kt`).
- **Pixel art** lives in [`app/src/main/assets/sprites.txt`](app/src/main/assets/sprites.txt): one
  character per pixel and a palette. The app draws it, and `tools/` reads the same file for the
  icon and the store graphics. Change a drawing there, nowhere else.

## 🧪 Tests

`domain` tests the rules, plays whole runs step by step (a release that would change what a
challenge link replays fails there) and measures the difficulty with bots; `app` tests the ViewModel, the stored state, the flows
through `MainActivity` and every screen by screenshot, with the accessibility checks.

## 📦 Run it

```bash
source scripts/env.sh
./gradlew :apps:slipper:app:installDebug   # on a phone or an emulator, from the repo root
```

Every other command (tests, store graphics, release): [OPERATIONS.md](OPERATIONS.md). Look:
[DESIGN.md](DESIGN.md). Version history: [release-notes.md](release-notes.md).
