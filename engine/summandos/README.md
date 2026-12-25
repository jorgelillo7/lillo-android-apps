# Summandos

**Sumandos** in Spanish: a soldier and his platoon run up a track shooting the enemies coming the
other way; maths gates grow or shrink the platoon, weapon crates make it deadlier but cost a gate.
Package `com.jorgelillo.summandos`. Plan and scope: [docs/plans/fake-ad-games.md](../../docs/plans/fake-ad-games.md).
Look: [DESIGN.md](DESIGN.md). Commands: [OPERATIONS.md](OPERATIONS.md).

The name joins *summands*, the numbers that are added, and *commandos*, the squad that turns them
into soldiers (Spanish "Sumandos": *sumandos* and *comandos*); the About card says so.

<p align="center">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/01.png" width="180" alt="The menu">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/02.png" width="180" alt="A choice of gates">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/03.png" width="180" alt="A boss">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/07.png" width="180" alt="The level map">
</p>

Status: [on Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.summandos).

```bash
scripts/engine-assets.sh engine/summandos    # fetch the 3D models, once
scripts/godot.sh --path engine/summandos     # open in the Godot editor and press play
scripts/engine-test.sh engine/summandos      # tests
```

## How it plays

- Four ranks, each with its operations under its name on the menu and a "How to play" card
  behind the corner "?": **Recruit** (+ − ×2 ÷2), **Soldier** (percentages and small sums),
  **Captain** (powers, roots and equations for x, with a 5-second pause to think before a few
  gates) and **Legend**: 10 levels of two-step sums ("2³−5", "√144÷3", "3x+4=x+18") with a 5-second pause
  at every gate, where the worse gate loses the level at once.
- 30 generated levels per rank (10 in Legend), the same every time, each winnable by the best choices; 1–3 stars
  by soldiers left, the next level opening on a win; a boss every fifth level with a health bar, which eats soldiers until shot down; enemies take several shots, so a weapon shows.
- **Endless**, once every rank's last level is won (or after seven quick taps on the menu's crossbowman): levels one after another, harder each time up to the 30th,
  until one is lost; the levels cleared are the record, shown on every level's card (`SummandosLevel.endless`, `SummandosProgress`).
- A **daily level** from the date, the same for everybody that day, with its stars and the days won
  (`SummandosLevel.daily`). The days in a row show from two on, and a won
  one can be sent to the group as text.
- **Practice**: pick the operations and how they are written; one level after
  another, with no stars and no record.
- **Leaders** for the squad, earned with stars (barbarian 30, knight 90, mage 180), and a **page of
  bosses** (the menu's skull) with the ones beaten. They change nothing in a run.
- After a level with a wrong gate, the result names the one that cost the most.
- Recruit level 1 teaches on its first play: steer to the better gate, then stand in front of the
  first wave (`game/tutorial.gd`, `view/hint.gd`).
- A paged level map, menus over an animated backdrop, night mode, a squad colour, English and
  Spanish, upright and sideways.

## Structure

```
main.gd              entry point: wires game/ and view/, input, pause, back button, command-line options
game/level.gd        level data (rows of choices, enemy waves) and the level generator
game/run.gd          one run without drawing: steering, gates, aimed shooting at waves in lanes,
                     clashes, thinking pauses
game/progress.gd     stars per mode and level, saved; which levels are open; the endless record;
                     the daily level's stars and days won
game/levels_ahead.gd  generates the next levels on a worker thread so starting one never waits
game/cards.gd        the menu's Endless and daily lines, the endless result line, where the
                     pause and result cards' buttons lead
game/leaders.gd      the squad's leaders and the stars each one asks for
game/steer.gd        how far a finger's drag moves the squad
game/tutorial.gd     which hint Recruit level 1's first play shows, and that it was shown
game/palette.gd      the colour themes (sunset, night): every colour the game uses
game/texts.gd        every word on screen, English and Spanish
view/world.gd        the 3D world: track, gates, squad, enemies, boss, bullets, chase camera
view/ui.gd           the screens: menu, level map, HUD, pause card, result card
view/hint.gd         the first level's hint: a line of text over a sliding fingertip
view/models.gd       loads the third-party models and builds the team-coloured characters
view/portraits.gd    the bosses' head-and-shoulders pictures, rendered once from their models
view/ring.gd         the countdown ring
view/scenery.gd      the bridge, river, banks and hills around the track
view/*.gdshader      fade (key art), sign (gate signs), water
assets/icons/        launcher icons, written by tools/generate_icon.py
assets/models/       KayKit adventurers and skeletons (CC0), listed in models.txt, fetched by
                     scripts/engine-assets.sh; without them the game draws its own figures. The
                     Golem and Necromancer bosses come from a bought pack copied in from this Mac
                     (OPERATIONS.md); without it a free skeleton stands in
assets/props/        scenery props (KayKit, CC0)
assets/bosses/       the dragon boss model
assets/art/          key art, badges and icons drawn for the screens
assets/weapons/      Kenney Blaster Kit pistol and launcher (CC0), on weapon crates and in the HUD
assets/sounds/       effects and the two music loops, synthesised by tools/generate_sounds.py
store/               play-icon-512.png, feature-art.png, icon-art.png
tools/               generate_icon.py, generate_sounds.py, balance.gd (difficulty report),
                     capture_store_screenshots.sh + generate_store_assets.py (Play listing
                     graphics), smoke_test.sh (the release APK played on the emulator),
                     samples/ (progress files), art/illustrations.py (2D art with Gemini,
                     prompts in art/prompts/), blender/props.py and blender/boss.py (scenery
                     props, the dragon boss)
engine-profile.py    the Godot modules the slim engine leaves out (slim-engine skill)
store/raw/<locale>/  raw store screenshots, phone 1080x2424 (raw-tablet/: 2560x1600), off-screen
play/                Gradle module :engine:summandos:play, Gradle Play Publisher only (publishes the
                     listing); src/main/play/ holds the listing texts, graphics and release notes
release-notes.md     version history
tests/               GUT tests: runs, levels (and those ahead), progress, daily, endless, boss camera,
                     gate feel, signs and text, models, palette, tutorial, cards, the two
                     languages' texts, the addon link
```
