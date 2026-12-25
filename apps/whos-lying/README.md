<div align="center">

<img src="store/play-icon-512.png" width="112" alt="Who's lying? icon" />

# 🕵️ Who's lying? · ¿Quién miente?

**The impostor word game for groups, on one phone. Free forever: every pack, no ads, no subscriptions.**

[On Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.whoslying).

</div>

<p align="center">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/01.png" width="180" alt="A secret card">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/03.png" width="180" alt="The vote">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/04.png" width="180" alt="The result">
<img src="app/src/main/play/listings/en-US/graphics/phone-screenshots/05.png" width="180" alt="Drawing mode">
</p>

## ✨ Features

- 🕵️ **Original:** everyone is told their role; impostors get no word, or a *similar* one as a hint; optional **impostor's last guess**: an impostor voted out wins alone by naming the word. A guess counts however it is typed, and the group has the last word on a near miss or a wrong one
- 🎭 **Mysterious:** nobody is told their role; impostors get a similar word without knowing it; optional **Journalists** with no word, who win by guessing it when voted out
- 🌀 **Chaos:** Original with hints and a random number of impostors up to half the group; one game in five goes past it, one in five everyone is an impostor (no hints); never scored
- 👥 Impostors and journalists together are at most half the group; setup warns at the cap
- 📦 21 built-in packs, 600+ words per language (Spanish, English), each with two similar words, written for this app; multi-select grid
- 🎄 **Seasonal packs** shipped in the app: the Christmas pack is offered first, with a "new" tag, from 1 December to 6 January, and not at all outside it
- 🧪 **Sample round** for a host with no group yet: three made-up players, one fixed Original deal, played on the real screens; nothing is saved
- 📝 **Your own packs:** one word per line, `word / similar / similar…` (similar words are optional; the impostor gets one at random), with an emoji of your choice
- 🔁 No word repeats until ~90% of the chosen packs were played, then the oldest come back first; setup shows how many are left
- ⏱️ Optional discussion timer (1–24 min, recommended ~1 min per player): tap to pause, "+1 min" to extend; a short beep at ten seconds; at zero it beeps, shows "Time's up!" and forces the vote
- 🎨 **Drawing mode** (with any mode): clues are drawn together on one canvas (7 inks and a colour wheel, undo, clear) instead of said; the drawing is shown and shareable at the end
- 🏆 **Matches**: 3/5/7/10 rounds or no limit (rounds and time follow the group size); winners score (civilians 5, impostors/journalists 15), ranking with rounds left, final podium with confetti, shareable as text; the home continues a match half played or starts a new one
- 🥸 **Who lies best:** games and wins on each side and times caught, per player and across matches; can be cleared
- 🛟 The screen stays on during a round, and leaving one, or deleting a pack, asks first
- 📘 In-app guide to every mode (home → Modes, or "Which mode?" in setup)
- ⚙️ Settings (info icon, top right of the home): in-app language (Android 13+), look, rules, modes, the welcome note, share with friends, rate, privacy
- 🚩 Report a word from the result: opens a prefilled Google Form in the browser (the app itself never goes online)
- 🚫 No ads, no accounts, no network, no data collected
- 🔗 Share your own word packs by link or QR code (`jorgelillo7.github.io/p/#…`, the pack travels in the link): open it, share it to the app from a chat, or paste it in Packs → Import
- ✏️ The included packs can be copied into your own and edited (they ship with the app, so the originals stay as they are)
- 🌗 Two looks, cream by day and navy by night: Auto follows the phone, or pick Light or Dark in Settings
- 🖼️ Illustrated in one glossy 3D-cartoon style: a character per role on the secret card, a picture per pack, a scene on every round screen (drawn by `tools/art/illustrations.py`, prompts kept in the script)

## 🏗️ Architecture

| Module | What lives there |
|---|---|
| `domain` | Pure Kotlin: roles and dealing (`Game.deal`), votes, the last guess of journalists and impostors (accent/case-insensitive), outcomes, Chaos, match scoring, each player's record (`PlayerStats`), word picker, built-in and seasonal packs, the sample round, pack links (`PackShare`). Unit tested. |
| `app` | Compose UI, one `GameViewModel` (the round in progress in its saved state), core's `JsonStore` (players, settings, custom packs, recent words, scores, records), navigation-compose. |

In Mysterious impostors see exactly the same screen as civilians (just a different word), so nothing
gives them away; only journalists are told their role. Original and Chaos tell everyone theirs.

## 📦 Run it

```bash
source scripts/env.sh
./gradlew :apps:whos-lying:app:installDebug   # on a phone or an emulator, from the repo root
```

Every other command (tests, store graphics, release): [OPERATIONS.md](OPERATIONS.md). Look:
[DESIGN.md](DESIGN.md). Version history: [release-notes.md](release-notes.md).
