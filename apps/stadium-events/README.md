<div align="center">

<img src="store/play-icon-512.png" width="112" alt="Busy day? icon" />

# 🏟️ Busy day? Metropolitano · ¿Hay jaleo? Metropolitano

**Is there a match, a concert or a final at the Riyadh Air Metropolitano tomorrow? For the
neighbours around it, with nothing to set up.**

[On Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.stadiumevents).

</div>

<p align="center">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/01.png" width="180" alt="A match tomorrow">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/04.png" width="180" alt="A quiet day">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/06.png" width="180" alt="A final">
</p>

## ✨ Features

- 🔔 One answer, in big letters: **"YES, it'll be busy"** (what, when, from when it gets busy),
  **"MAYBE busy"** or **"NO, a quiet day"**, in Spanish or English; amber for a match, coral for the biggest days (concerts, finals, Champions League, Real Madrid and Barcelona), green for a quiet day
- 🗓️ The next three busy days below it; LaLiga matches without a fixed day name both
  days, "to be confirmed"; concert tours count their nights. A tap on one tells someone about it or opens its official page
- 🕰️ With events checked more than 48 hours ago it does not promise a quiet day: "PROBABLY not", and when it last checked
- 🌙 A reminder **the evening before** every busy day (19:00), on from the first launch, and
  **that morning** (09:00) if the evening's did not arrive; never at night, never twice for a day
- 🏠 Home-screen widget with tomorrow's answer, today's on an event day until about three hours after its start (the screen shows both); light or dark with the phone, down to one row high, and shown as it is in the widget picker
- 📰 Where the data comes from, on screen: the stadium's official agenda and Atlético de Madrid's
  fixtures, merged daily into `https://jorgelillo7.github.io/stadium/events.json`
- 👵 Made for 50–70 year olds: light theme, large text, one screen; dark if the phone is, or if
  picked in About → Appearance
- 🚫 No ads, no account, no location, no analytics: the app only downloads that public file

## 🧱 How it is built

- `domain/` (pure Kotlin): the feed model (`Feed.kt`) and the rules (`Jaleo.kt`: the answer for a day,
  the next busy days, "about 2 h before", short titles, which reminder is due)
- `app/`: one Compose screen and its ViewModel; `data/FeedRepository` (plain HTTP GET, the last copy
  kept in a `JsonStore` for offline use); `evening/` (one WorkManager job at 09:00 and 19:00:
  download, the reminder that is due by the clock, widget, next run); `widget/` (Glance)
- The feed is built by `scripts/stadium_events.py` in the `jorgelillo7.github.io` repo (daily GitHub
  Actions job). Plan and decisions: [docs/plans/stadium-events.md](../../docs/plans/stadium-events.md)

## 📦 Run it

```bash
source scripts/env.sh
./gradlew :apps:stadium-events:app:installDebug   # on a phone or an emulator, from the repo root
```

Every other command: [OPERATIONS.md](OPERATIONS.md) · Colours and components: [DESIGN.md](DESIGN.md) ·
History: [release-notes.md](release-notes.md)
