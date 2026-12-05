# El Gran Llorón 3.0: penalties

"¿Quién llora esta jornada?": a penalty shootout with cards, starring the league's seven managers.
Behaviour: [openspec/specs/league-cards/](../../openspec/specs/league-cards/). Look:
[DESIGN.md](DESIGN.md). Commands: [OPERATIONS.md](OPERATIONS.md). History:
[release-notes.md](release-notes.md).

**Status: on Google Play** (`com.jorgelillo.leaguecards`). 3.0 (versionCode 19) replaced the 2.x
auto-battler with the same package, upload key and save store: the manager picked in 2.x carries
over, nothing else does. The 2.x shop, jornada codes and link plugin live in git history, up to
the `league-cards/v18` tag; `game/catalog.gd` (all but the managers) and the arena replay in
`view/arena_view.gd` (`show_squads`, `replay`, `portrait` and what they call) are 2.x code still
in the tree and unused by 3.0.

## How it plays
- **A kick:** the shooter picks a card from the hand and drags to the goal; the keeper dives left,
  stays or dives right. Where the ball goes and where the keeper went decide it; the cards tip it.
- **Cards:** 24, in four rarities (cantera, plata, oro, leyenda). Shooters have power and aim,
  keepers reach and reflexes, and some a trick. The seven managers are the legends, each with
  their habit. A side lines up its five best shooters and its best keeper; a repeated card levels
  up.
- **Tournament:** pick your manager, a random knockout of eight (quarter-finals, semi-final,
  final). Before each match a pack of three: keep one card or a training that levels the shooters
  or the keeper. A chart compares your side with the rival's, and previews the card marked. Lose,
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
                   cards/, avatars/, art/ (icon art), ui/ (stat icons, title banner), sounds/
tools/             pen_balance.gd, generate_kit.py, generate_sounds.py, art/ (icon, portraits,
                   UI art), store captures and graphics, smoke_test.sh, blender/
tests/             GUT: scripts/engine-test.sh engine/league-cards
addons/lillo_core  link to engine/core/addons/lillo_core (LilloSkin and LilloStatChart included)
```
