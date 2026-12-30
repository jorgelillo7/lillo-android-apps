# engine/

Games built with Godot instead of Kotlin and Compose. Games written in Compose stay in `apps/`: this
folder is about the tool, not the genre.

| Game | What it is |
|---|---|
| [`summandos`](summandos/README.md) | Sumandos: a crowd that grows by gates of sums |
| [`league-cards`](league-cards/README.md) | El Gran Llorón: penalties with cards |
| [`minigolf`](minigolf/README.md) | Putt Dash: a minigolf race, with a ball simulated by us |
| [`lillomon`](lillomon/README.md) | Lillomon: a creature-collecting RPG, in open testing |

## The shared core

`core/` is a Godot project that holds one addon, `addons/lillo_core`, and its tests. A game links it
(a symlink), never copies it.

```mermaid
flowchart LR
  base["save, ui, dev"] --> all["all four games"]
  crowd["crowd"] --> C["league-cards"]
  crowd --> S["summandos"]
  maths["maths"] --> S
  render["render"] --> C
  render --> S
  render --> G["minigolf"]
  platform["platform"] --> S
  platform --> G
  platform --> L["lillomon"]
```

What each class does is in the comment at its top, and what it holds to in
[`openspec/specs/engine-core/`](../openspec/specs/engine-core/).

| Folder | Classes (`Lillo…`) |
|---|---|
| `save/` | `Settings` (what is kept on the phone, with a backup), `Daily` (the day's number) |
| `ui/` | `Theme` and `Texts` (typefaces, buttons, shared words); `Audio`; `Back`, `SafeArea`, `Fit` (the phone's button, cutouts, cards too big); `Keys` (menus by controller or keyboard); `Transition` (flashes, bars and fades between scenes); `LevelMap`, `UnlockRow`, `SwatchPicker`, `StatChart`; `About`, `InfoCard`; `Skin`, `IconButton`, `Stars`, `Backdrop`, `Sticker`, `ModelStage`, `Fx`; `Colours` (colour blindness checks); `SecretTaps` |
| `crowd/` | `Formation`, `CrowdView`, `PoseBaker`, `AnimatedCrowd` (hundreds on screen in few draw calls), `Figure` (characters with no model file) |
| `render/` | `Materials`, `Burst`, `Sky`, `RibbonTrail` |
| `maths/` | `Gate`, `MathPuzzle` |
| `platform/` | `Android` (the link a game was opened with, sharing text) |
| `dev/` | `Args` (options after `--`), `Capture` (screenshots), `keep_animations.gd` (drops a model's unused clips) |

`core/tools/lillo_sfx.py` is the synthesiser every game's sounds come from; the two typefaces are in `fonts/`.

## A game's layout

```
engine/<game>/
  README.md, DESIGN.md, OPERATIONS.md, release-notes.md
  project.godot, export_presets.cfg, engine-profile.py   the project, its export, what its engine leaves out
  main.tscn, main.gd      entry point: wires game/ and view/ (league-cards: penalties)
  game/                   rules, words and palette, without drawing; unit tested
  view/                   drawing: the world and the screens; no rules
  assets/                 what the game loads (models listed in models/models.txt are fetched, not committed)
  tests/                  GUT tests, each cited by openspec/specs/<game>/
  tools/                  generators, balance report, smoke test
  store/, play/           sources of the listing's pictures; the listing itself
  addons/lillo_core       symlink to the core
```

## Rules

- **Reuse first**: anything a second game would need lives in the core from the start, with its tests
  there. Core classes take colours and callbacks as arguments and never read a game's palette or progress.
- **Rules apart from drawing**: `game/` never touches a node; `view/` never decides an outcome.
- **Upright and sideways**: a turned phone gets a real layout, never a stretched one (sensor
  orientation, `canvas_items` / `expand`).
- **A new `class_name` needs an import** before other scripts can name it; `engine-test.sh` and
  `engine-export.sh` do it.
- **Models**: pinned by URL and SHA-256 in `assets/models/models.txt`, and a game still runs without them.
  A small free CC0 kit used whole may be committed, credited on the About card.
- **Crowds use `LilloPoseBaker`**; only the few hero characters play a whole animation.

## Bought assets

Packs we paid for never go in this public repo, whatever their licence: where they are kept and the three
checks that stop them are in [OPERATIONS.md](OPERATIONS.md#bought-assets).

## Where next

- Run, test, screenshot, export, large screens, upgrades: [OPERATIONS.md](OPERATIONS.md)
- Working on a game: the [`engine-game`](../.claude/skills/engine-game/SKILL.md) skill
- Plans and the technology study: [docs/README.md](../docs/README.md#plans)
