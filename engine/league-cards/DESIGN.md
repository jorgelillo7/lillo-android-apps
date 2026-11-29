# League Cards 2.0: design

Colours are in `game/palette.gd`; `tests/test_palette.gd` checks them with `LilloColours` (core)
for every kind of colour vision and for text contrast, as the repo's guide (`docs/design.md`) asks
of every app. Like Summandos, the game draws its own UI: white text always carries a dark outline,
and fills behind unoutlined text keep 4.5:1.

## Readability
- **Type** shows as a coloured disc under each unit, with a prop of the same colour:
  - defender: blue (`2b6fd6`), with a shield;
  - forward: orange (`f2a20c`), with a lance;
  - winger: green (`13a06f`), with a bow;
  - keeper: pink (`e05aa8`), with gloves.

  The shop cards, the plates' counts and the triangle legend use the same colours.
- **Team** shows as the body and cap, in the seat's colour. The home kit is the character's colour
  in the 1.x deck, as League Cards 1.x shows each character; the away kit is a dark tone of it:

  | Seat | Home | Away and fill |
  |---|---|---|
  | ManuPodcast | salmon `f39679` | `57362c` |
  | LlorosFabio | pink `e86f9c` | `a24e6d` |
  | excelLucen | green `4cc38a` | `1d4a34` |
  | pabloChanchus | teal `2ec4b6` | `114742` |
  | rubenTodoONada | gold `e5b33e` | `453613` |
  | Nostrajavi | blue `53bdeb` | `204859` |
  | lillogafe | light green `7ad06b` | `294724` |
  | El Invitado | white `f2f2f2` | `5c5c5c` |

  - The player always plays at home. The rival switches to away when the two home kits would look
    alike to anyone (`Palette.kits()`), as in football.
  - The pitch is a darker green (`2f7d3c` / `38893f`), so every home kit stands out on it.
  - A star's cap is gold, or ink on Rubén's gold kit.
  - Plates and the "¿Quién eres?" buttons are each seat's dark tone, with its home kit as the lip.
  - The stands mix the eight home colours, and the momentum bar shows both kits.
- **Level** shows as size:
  - canteranos are small;
  - level 1 is normal size;
  - level 2 is bigger, with a wider disc;
  - stars are the biggest, with a gold cap and a gold disc.
- **During a clash**, each unit has a health bar, and a bar at the bottom shows each side's share of
  health left. A star's ability calls out its name ("¡EL MURO AGUANTA!").

## The players
Footballers from Kenney's Animated Characters (CC0), committed whole in `assets/players/` with
their licence: one model with idle, run and jump clips.
- **The kit** is ours: `tools/generate_kit.py` draws a shirt with short sleeves and a collar,
  shorts, socks and black boots on Kenney's skater skin (`kit.png`), with a mask (`kit_mask.png`)
  that `view/kit.gdshader` fills with the team's colours. Shirt and socks take the kit colour, the
  shorts a darker or lighter tone of it. The keeper wears the team's other tone, as keepers do.
- **Type** shows on the coloured disc and on its short name (DEF, DEL, EXT, POR) lying on the
  grass, so it never rests on colour alone.
- **Moves:** idle, a run to their places and on every attack, a jump to celebrate an asalto won;
  they lie down when they fall or are injured. A star also wears a floating gold crown.
- Without the model the arena draws the `LilloFigure` figures with props.

## The stadium
A stadium at night, built from the engine's shapes (no bought models):
- four tiers of stands all round, full of fans in the eight teams' colours;
- a floodlight on each corner, with glow, and the sun's shadows under every player;
- goals with see-through nets, corner flags, penalty spots and arcs;
- LED boards in the teams' colours down the touchlines, and "#NOALOS · CLAUSULAZOS" either side of
  the far goal;
- the royal box with the crying cup and the reporter, in the far stand.

## Type
Luckiest Guy for titles and numbers, Fredoka for text meant to be read. Both are in
`lillo_core/fonts/`, shared with Summandos.

## Screens
- **Home:** division, titles, Grandes Llorones, finals won against each friend, and the nemesis
  ("Fabio te ha eliminado 3 veces. Revancha."). Buttons: Torneo, the week's Jornada, the jornada's
  table, and changing manager.
- **¿Quién eres?:** the seven managers plus Invitado, each in its colour with its power's name.
  Home shows your power whole (good and bad side).
- **The draw:** the round's duels with yours first, the rival's house, TOC and rule, its power, Rubén's
  coin when he plays, and the
  rival's line for the draw.
- **The shop:**
  - the plates (hearts, counts by type);
  - the reporter's tip, which is always true;
  - shield and clausulazo buttons;
  - five cards, tagged CONTRA and ¡FUSIÓN!;
  - Caja, Vender, Renovar and ¡A la arena!;
  - the triangle.
- **The fight:** ×2, Saltar, the momentum bar, and banners for clausulazos, injuries, the veda and
  what each seat's power did that asalto.
- **Duel over:** a victory, a trip to the repesca or a trip to the final del llanto, with the
  rival's real line.
- **The end:**
  - the result and its ending text;
  - the change of division;
  - the chronicle's front page;
  - Compartir en el grupo (WhatsApp, as text);
  - in the jornada, the code to copy.

## Still placeholder
- The fans are `LilloFigure`; the stadium is boxes, cylinders and Label3D.
- There is no icon, no sound and no Gemini art (`tasks.md` § 3).
- Portrait only.
