# Lillomon: design

A 2D top-down world in 16-bit pixel art, set in the Corredor del Henares, and fights seen from the
side with the two creatures on a painted street. Everything is our own: places, creatures, names,
mechanics and words (scope: this game's README).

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
| The name: face / shine / slab | `#FFC93C` / `#FFF1B8` / `#E2553A` |

Each of the ten elements and the four states has its colour (`ELEMENT`, `STATE`): a technique's
button, its chip and a creature's chips all wear it.

## Pieces

- **Chips**: element (one or two), temperament (picture and name; the picture alone in a fight
  when the creature has two elements) and state.
- **Cards**: paper with an ink border; a technique card explains itself in full.
- **Type**: one face, Jersey 15 (`LillomonFonts`), a pixel face like everything else on screen;
  titles differ by size and colour. It is narrow, so text is drawn 1.15 times the size written.
- **Buttons**: `LilloTheme.button`, teal with a darker lip and the 4 px corner of every box
  (`LillomonWidgets.CORNER`); a technique's button is its element's colour.
- **Creatures**: 64x64 sprites shown with square pixels, facing left-front; the mascot is the style
  reference of the rest (`tools/art/creatures.py`). In a fight the player's own is seen from behind
  (`tools/art/backs.py`; every creature has its back).
- **People**: walking figures a tile wide, drawn at the world's grain by `tools/art/people.py` from
  the cast in `tools/generate_actors.py`. Bodies are what tell people apart, so the build sets the
  proportions and nobody is a doll with a huge head: a child is about two heads tall (the hero is
  a child, 46 pixels), an adult two and a half to three (52 to 60 pixels), an elder as tall as a
  teenager and stooped. Each sheet is a stand and two steps for each way faced, with a soft
  shadow under the feet; the hero is the style reference of the rest. Who speaks often or fights
  has a portrait in the anime line of the heroes', and who fights a whole figure in pixels behind
  their creature. On a sideways screen under 1000 wide (a fold) the figure is not drawn in a fight: the two plates need its room, and the seals say a trainer brings the foes. Portraits are drawn smooth, not in the world's grain: 440 pixels a side for the
  dialogue box, 640 for those shown big (the heroes' where the player picks one, Aunt Tere's in her
  introduction; `SIDE` and `BIG` in `tools/art/portraits.py`). They import as lossy WebP, to
  keep the download small.
- **Places under a roof**: a floor and a wall are two terrains; the wall is dark from above and
  shows a face eight pixels tall wherever the tile below it is not wall (`walled` in
  `tools/generate_tiles.py`), and the floor is shaded under it. The cathedral of scrap and a
  room at home are built from the same two pieces in other colours.
- **The world in one grain**: a tile is 32 pixels. The ground, the trees and the furniture come
  from `tools/generate_tiles.py`, which takes the tile's size as a parameter: three tones a
  material, light from the top left, a dark navy outline one pixel wide and never black. The
  grass is pale with a sparse dither; tall grass is darker and tufted, and the top row of a patch lifts its blades over the
  tile behind it; paths are warm sand with
  round edges and wind ripples; water has a dark shoreline. The buildings are drawn by
  `tools/art/buildings.py` over a block-in that fixes their tiles and doors, and read back one
  colour a pixel. A house is four to six tiles wide and half roof. A picture drawn finer or
  coarser than the tiles does not go on the map.
- **Places drawn by code**: the landmarks of a place may be drawn by a generator of its own,
  `tools/generate_<place>.py` on `tools/kit.py` (the road east of Meco is `generate_villanueva.py`, Azuqueca and its ponds `generate_azuqueca.py`, Guadalajara `generate_guadalajara.py`, the countryside and Hita `generate_hita.py`), at the same grain and with the same
  three tones and navy outline. A landmark that is ground and not a wall (a hill, the hump of the
  tractor track) is listed in `LillomonTown.OPEN_GROUND`, so it throws no wall's shade. Somebody
  who needs a figure of their own and is close to one already drawn is recoloured from it
  (`tools/art/recoloured.py`): no crest, no brand, no likeness of anybody.
- **A room** is a floor (`tarima`), a wall seen from above round it (`pared`) and a back wall face
  on (`frente`), with the furniture standing against it.
- **Screens** are built for both ways round: one column upright, two side by side when wide.

## One grain in a fight

Everything behind the fight's boxes is drawn in pixels four screen measures wide
(`LillomonBattleView.PIXEL`): a creature's 64-pixel picture at four times its size, the backdrop
(420 x 560, cut by `tools/art/scenes.py`: two fifths of open ground, the scenery, two fifths of
clouded sky, its white tinted toward the horizon so no blank band crosses an upright screen; a place
under a roof has scenery to the top instead) at the same four with its ground brought under the creatures' feet, a trainer's
figure (`tools/art/trainers.py`, 160 pixels tall at half that grain, so a face reads), and attacks and bursts on a canvas of that grain (`LillomonEffects.canvas`). A
new picture for a fight is made for this grain; nothing there is drawn at the screen's own
resolution. A creature is drawn by its class (`LillomonSizes`, from the metres in the bestiary): each
of its picture's pixels takes a whole number of screen pixels, from 4 for the smallest standing far to
8 for the largest standing near, and the player's own, near, is always over the same creature
far. A picture on a 96 grid is told by its width and needs no other code. Upright the two stand on a
diagonal, the player's near at the lower left and the foe far at the upper right with its trainer
behind, the far one's feet about the middle of the scene and never further over the near one's head than a fifth of it, so the two face each other and a taller screen shares its spare height between sky and ground. Near, no creature takes under 7 pixels. The strip of words keeps the height of three lines, so nothing over it moves when they change. A wide
sideways screen is staged the same way over its whole height: the near creature at the left over the
words, the far one at the right over the four cards, each plate on its post beside its creature. Creatures breathe and wash white when hit. The
message box and the buttons sit on a plain ink base (`LillomonBackdrop.base`), so the scene never
shows between them; on a wide sideways screen there is no base and they lie over the floor; on a
nearer-square sideways screen each creature's plate is one line and its bars, clear of the heads.

## A fight's buttons and boxes

Upright the choices are four cards two by two: three techniques and Rest. A card has a darker tile at
its left with its element's picture (`LillomonWidgets.icon`, 11 x 11 dots, one for each element),
its name, its cost in breath at the top right and under the name a line in white with an ink outline
(its element as a word and its power, or what it raises or lowers). Over the cards one row holds the
strengths as round stamps of the pass and, at the right, team, bag and flee as small signs in the
colours of the road's (`LillomonBattleView.SIGN`: blue, brown, green), each a picture over its word.
Sideways a technique's button keeps its cost at the left and its line where the screen has room
(`CARD_WIDE_ROOM`). The element is never told by the button's colour alone. A hit's edge is an arrow at the right, with its
word upright, and "?" for a species not met; on a one-line button sideways it stands small over the cost,
clear of the name and of the spark. A technique that cannot be paid is a flat ink button with its
cost and "not enough breath" in the low-health amber. Gold (`XP`) means "this one": the strength chosen,
the edge of a leader's call, and the edge of Rest when nothing else can be done.

A status box is a plate on a post, as a sign by the road: the foe's in sign blue (`PLATE`) with a
white edge and white words, the player's on paper with an ink edge. A leader's call is a yellow
warning sign on the foe's plate (`WARNING`, ink words and edge). Every bar has its mark in front
(`LillomonWidgets.health_mark`, `breath_mark`), the player's own bars their numbers after, and a team
its seals in a slim row over the name (`team_token`; on a rows screen beside the name while they fit), so the name is never cut: a gold seal with a paw standing, bitten when under half its
health, with a dot in the state's colour when ailing, grey and split when fallen, ringed when out. A
foe's seals tell only standing, out and fallen, and its bars carry no numbers.

## Menus on a sheet

Every menu opened from the world (team, page, techniques, bag, box, bestiary, pass, shop, the
demo's end) is a paper sheet with a 4 px ink edge, square corners and a hard shadow, laid on a
cloth of 24 px squares in two teal tones (`CLOTH`, `CLOTH_LIGHT`). A sheet whose contents
outgrow the screen is shrunk until all of it shows; no line of text is cut with an ellipsis.

## Fight marks

The bubble over whoever would fight if asked comes in three shapes, so that shape and not only
colour tells them apart at the size of the map, on light and on dark ground:

| Who | Picture | Look |
|---|---|---|
| A trainer | `assets/objects/fight.png` | the pale bubble with crossed swords |
| A trainer of a leader's grade | `fight_grade.png` | the same bubble in gold with a darker gold rim, a star standing over it |
| A stamp leader | `fight_leader.png` | the gold bubble with a crown standing over it |

The two gold ones are drawn from the plain one by `tools/generate_fight_marks.py`. All three bob the
same way; the game has no setting for reduced motion. The minimap shows no trainers, so it has no
mark of them.
