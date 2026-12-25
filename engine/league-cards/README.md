# El Gran Llorón ("¿Quién llora esta jornada?")

A penalty shootout with cards, starring the seven managers of a fantasy league.
Behaviour: [openspec/specs/league-cards/](../../openspec/specs/league-cards/). Look:
[DESIGN.md](DESIGN.md). Commands: [OPERATIONS.md](OPERATIONS.md). History:
[release-notes.md](release-notes.md).

<p align="center">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/05.png" width="180" alt="Home screen">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/01.png" width="180" alt="Aiming a penalty">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/02.png" width="180" alt="Keeping one card of a pack">
</p>

Status: [on Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.leaguecards).

```bash
scripts/godot.sh --path engine/league-cards     # open in the Godot editor and press play
scripts/engine-test.sh engine/league-cards      # tests
```

## How it plays
- **A kick:** the strongest shooter left is chosen, or tap another, and drag to the goal: a circle
  shows where that card's shot can fall. The keeper dives left, stays or dives right, with no clock. Where the ball goes and where the keeper went decide it; the cards tip it.
- **Cards:** 24, in four rarities (cantera, plata, oro, leyenda). Shooters have power and aim,
  keepers reach and reflexes, and some a trick. The seven managers are the legends, each with
  their habit. A side lines up its five best shooters and its best keeper; a repeated card levels
  up.
- **Tournament:** pick your manager, a random knockout of eight (quarter-finals, semi-final,
  final). Before each match a pack of three: keep one card or a training that levels the shooters
  or the keeper, and the shootout starts. A chart compares your side with the rival's, and previews the card marked. Lose,
  and retry the same match with the same team. Win the final or give up; the next tournament
  starts from the youth team again.
- **2 players:** each picks a manager and keeps one card of a pack, then a real shootout (five
  each, over once decided, then sudden death). Between aiming and keeping a curtain asks to pass
  the phone, so the keeper never sees the shot.
- Upright and sideways; Spanish only.

## Layout
```
penalties.gd       screens and flow: home, manager, bracket, pack, shootout, end, 2 players
game/              rules, no nodes: pen_cards (the cards), pen_progress (sides, lineup, stats),
                   cup (the tournament), shootout (kicks and rules), pen_texts (words), catalog
                   (the managers), palette
view/              penalty_view (the penalty end: camera, shooter, keeper, ball), arena_view (the
                   stadium it extends), models (footballers, long hair for the crowd), kit.gdshader
                   (team colours, and each fan's skin, hair and height), ui (labels, buttons,
                   cards, ribbons)
assets/            players/ (Kenney's Animated Characters, CC0, the kit and the ball), stadium/,
                   cards/, avatars/, art/ (icon art, pitch), ui/ (stat icons, title banner),
                   icons/ (launcher), sounds/
tools/             pen_balance.gd, generate_kit.py, generate_sounds.py, art/ (icon, portraits,
                   UI art), store captures and graphics, smoke_test.sh, blender/
tests/             GUT tests
play/              the Google Play listing and the release notes
addons/lillo_core  link to engine/core/addons/lillo_core (LilloSkin and LilloStatChart included)
```
