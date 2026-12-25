<div align="center">

<img src="store/play-icon-512.png" width="112" alt="Last one standing? icon" />

# 👑 Last one standing? · ¿Solo quedará uno?

**Casual tournaments among friends — cards, ping-pong, FIFA, anything. No account, no server.**

[On Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.tournaments).

</div>

<p align="center">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/01.png" width="180" alt="Results">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/05.png" width="180" alt="Swiss standings">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/06.png" width="180" alt="Sharing by QR code">
</p>

## ✨ Features

- ⚔️ **Knockout** for 2 to 64 players (byes spread with standard seeding) and a
  **two-sided bracket**: left half, right half, final in the middle. A phone held upright reads it
  one round at a time; landscape and tablets show it whole, fitted, with pinch to zoom (and
  −/Fit/+ buttons when the screen is not short and the bracket does not fit at full size)
- ♟️ **Swiss**: rounds by ranking without rematches, one bye per player, 3/1/0 points and the
  organised-play tie-breakers (OMW, GW, OGW, floored at 33 %); optional top 2/4/8 knockout. Past
  the recommended rounds pairing still goes by points, replaying a match only when nothing else is
  left; a Swiss set to the last two counts (everyone meets everyone, or all but one) pairs every
  round after the first from a round-robin rotation instead, so no rematch ever comes up; a result
  corrected after the top cut started seeds the cut again while it has no result. Without a cut,
  players level on every tie-breaker at the top share the title
- 🔄 **League**: everyone plays everyone once, and the table decides
- 🚪 A player can **leave halfway** (and come back): they keep their points and are not paired again
- ✏️ **Edit names** at any moment, and start a new one with the same players when it ends
- 🎲 Random draw, re-draw until the first result is in
- 📝 Best of 1, 3 or 5; results like "Pepe beat Luis 2–1" with an optional comment ("20 vidas a 0");
  only valid scores are offered
- 🏆 Victory line: the winner's connector turns gold, the champion's path is thicker, confetti
- 📲 **Another phone without a database**: the whole tournament travels inside a link / QR code
  (`https://jorgelillo7.github.io/t/#…`, data after the `#`, never sent to a server); import by
  opening it, sharing it to the app, or pasting it. A copy with a higher revision, or the same
  revision with other results (two phones each entered one), asks before it replaces the one on
  the phone. A link is checked before it is stored: every match in a place its tournament has
- 🖼️ Export the bracket or standings (both, when a Swiss has a cut) as an image, and every match as CSV
- 📊 Hall of fame across tournaments (by player name): titles, finals, record, win-rate bar
- 🚫 No permissions at all, no ads, no analytics
- 🌗 Two looks, day and night: Auto follows the phone, or pick Light or Dark in About → Appearance

## 🏗️ Architecture

| Piece | Where |
|---|---|
| `domain` | Pure Kotlin: model, bracket (seeding, byes, advancing), Swiss pairing and standings, two-sided layout, stats, CSV, share-link codec, library import. Unit tested. |
| `app` | Compose UI, `TournamentsViewModel`, core `JsonStore` (one JSON document on DataStore), navigation-compose, core `LilloQrCode` for the QR, PNG export drawn with `android.graphics.Canvas` and shared through core's FileProvider helpers |
| Links and privacy | `jorgelillo7.github.io`: `/t/`, `/.well-known/assetlinks.json`, `/privacy/tournaments/` |

Decisions and competitor notes: [docs/plans/tournaments.md](../../docs/plans/tournaments.md).

## 📦 Run it

```bash
source scripts/env.sh
./gradlew :apps:tournaments:app:installDebug   # on a phone or an emulator, from the repo root
```

Every other command (tests, store graphics, release): [OPERATIONS.md](OPERATIONS.md). Look:
[DESIGN.md](DESIGN.md). Version history: [release-notes.md](release-notes.md).
