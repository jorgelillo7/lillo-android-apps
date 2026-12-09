# Lillomon: design

A 2D top-down world in 16-bit pixel art, set in the Corredor del Henares, and fights seen from the
side with the two creatures on a painted street. Everything is our own: places, creatures, names,
mechanics and words (plan: [docs/plans/monster-rpg.md](../../docs/plans/monster-rpg.md)).

## Palette

Every colour is in `game/palette.gd`.

| Role | Colour |
|---|---|
| Ink (text, outlines) | `#28304E` |
| Paper (screens, cards) | `#F8F6EA` |
| Accent (titles) | `#E2553A` |
| Button / its lip | `#2F9E8F` / `#1F6F66` |
| Muted text | `#6B7388` |
| Health / low health | `#58C870` / `#E8B030` |
| Breath / experience | `#4F9BE0` / `#F0C040` |
| The name's letters | `#FF6A4D` `#FFC93C` `#6FD66B` `#4DB8FF` `#B88CFF` `#FF8A3C` |

Each of the ten elements and the four states has its colour (`ELEMENT`, `STATE`): a technique's
button, its chip and a creature's chips all wear it.

## Pieces

- **Chips**: element (one or two), temperament (picture and name; the picture alone in a fight
  when the creature has two elements) and state.
- **Cards**: paper with an ink border; a technique card explains itself in full.
- **Buttons**: `LilloTheme.button`, teal with a darker lip; a technique's button is its element's colour.
- **Creatures**: 64x64 sprites shown with square pixels, facing left-front; the mascot is the style
  reference of the rest (`tools/art/creatures.py`).
- **Screens** are built for both ways round: one column upright, two side by side when wide.
