<div align="center">

<img src="store/play-icon-512.png" width="112" alt="What next? icon" />

# 🎡 What next? · Decision Wheel

**¿Qué hacemos? · Ruleta** — spin to decide where to eat, what to do this weekend, or anything else.

[On Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.decisionwheel).

</div>

<p align="center">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/01.png" width="180" alt="The wheel">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/03.png" width="180" alt="A result">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/05.png" width="180" alt="Ready-made wheels">
</p>

## ✨ Features

- 🎡 **A wheel worth spinning:** flick it or tap *Spin!*; friction physics, a tick and a vibration for
  every slice, confetti at the end
- 📏 **What you see is the real chance:** each slice's size is its probability of winning
- 🔁 **Avoids repeats:** the last three accepted results get a smaller slice (25 %, 50 %, 75 %) for 30 days
- ✋ **Vetoes:** tap an option to take it out of this spin (great in groups), or take the winner out and spin again, for turns and raffles
- ⚖️ **More chances:** ×1, ×2 or ×3 per option, drawn that much wider
- 📒 **History:** results you accept with *Let's go!* are kept per wheel
- 📋 **Ready-made wheels** in Spanish and English, plus your own lists, pasted whole if you like
- 📤 **Share** a decision as text once it is accepted
- 🚫 No ads, no tracking, no network: everything stays on the phone
- ⭐ Favourite wheels first, and launcher shortcuts (long-press the icon) to favourite / recent wheels
- ♻️ Restore the example wheels you deleted, without touching your own
- 🌗 Two looks, day and night: Auto follows the phone, or pick Light or Dark in About → Appearance

## 🏗️ Architecture

| Module | What lives there |
|---|---|
| `domain` | Pure Kotlin: weights (chances, repeats, vetoes), slice geometry, pointer hit test, spin plan and easing, colour slots, tick synth, `AppState` (kotlinx.serialization). Unit tested, including a 20,000-spin check that results match slice sizes. |
| `app` | Compose UI (home, wheel, edit, history, about), one `WheelsViewModel`, persistence as one JSON document in core's `JsonStore`, launcher shortcuts (`data/Shortcuts.kt`), SoundPool tick, navigation-compose. |

The landing angle of a spin is uniform; the winner is whatever slice ends under the pointer. That
is why slice size = probability, with no hidden weighting.

## 🎨 Design

"Sunset" segments on warm paper by day and plum wine by night: coral, orange, sun, teal, blue, lilac (`ui/theme/WheelTheme.kt`).
Neighbouring slices never share a colour, and each option keeps its colour when others are vetoed.

## 📦 Run it

```bash
source scripts/env.sh
./gradlew :apps:decision-wheel:app:installDebug   # on a phone or an emulator, from the repo root
```

Every other command (tests, store graphics, release): [OPERATIONS.md](OPERATIONS.md). Look:
[DESIGN.md](DESIGN.md). Version history: [release-notes.md](release-notes.md).

Privacy policy: https://jorgelillo7.github.io/privacy/decision-wheel/
