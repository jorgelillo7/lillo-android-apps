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
- **Type** shows on the coloured disc and on its short name (DEF, DEL, EXT, POR) over the unit's
  head, always facing the camera, so it never rests on colour alone.
- **Rows** as a football team: forwards nearest the halfway line, then wingers, defenders and the
  keeper in goal (the simulation's front row is still the defenders: balls fly to them).
- **Moves:** idle, a run to their places, a jump to celebrate an asalto won; they lie down when
  they fall or are injured. A star also wears a floating gold crown.
- **Attacks are kicks:** the pack has no kick, so `view/models.gd` builds one on the idle pose
  (thigh back with the knee bent, then through and up), checked by `test_footballer.gd`. Every
  attack kicks a football (`ball.png`) at the target: defenders and forwards step in and drive it
  low, wingers and keepers lob it from where they stand. Attackers kick one after another, and each
  ball's shadow on the grass shows its height; the hit, the health bar and the fall land when the
  ball arrives.
- Without the model the arena draws the `LilloFigure` figures with props.

## Sound
Every sound is ours, synthesised by `tools/generate_sounds.py` with the core's `lillo_sfx.py`
(nothing sampled), and played through `LilloAudio` (sound, music and vibration switches):
- **soft**: sine and triangle tones only, gentle attacks, low volumes, the whole mix 6 dB down,
  no crowd noise (the league found the first mix harsh); a SONIDO switch on the home turns it off;
- a soft thump for every kick;
- a short pip when the asalto starts, three when the duel ends;
- a falling two-note warning for clausulazos, injuries and the veda;
- a coin for every signing, a sparkle for a fusion, a click for every button.

## The stadium
A stadium at night, built from the engine's shapes (no bought models):
- four tiers of stands all round, full of fans in the eight teams' colours;
- a floodlight on each corner, with glow, and the sun's shadows under every player;
- goals with see-through nets, corner flags, penalty spots and arcs;
- LED boards in the teams' colours down the touchlines, and "#NOALOS · CLAUSULAZOS" either side of
  the far goal;
- the royal box with the crying cup and the reporter, in the far stand.

## Interface colours
Colour only where it means something, as the repo's guide asks (`docs/design.md`):
- **brand** orange `e0662f`: the screen's one main action (Torneo, Al mercado, ¡A la arena!,
  Compartir);
- **secondary** `3d3756`: every other button, one tone for all;
- **text** white, **muted** `c9c4d8` for secondary lines;
- **gold** `ffc83d`: stars, money, trophies, the division and the friends' quotes;
- **danger** red `d9443b`: clausulazos, injuries, the veda, losses and hearts;
- **reporter** lilac `a791f5`: whatever the reporter says (his tip, his chronicle);
- the four **type** colours and the eight **team** colours, as above.

Button labels are white with a dark outline (the engine games' look), which reads on every fill:
thick on titles and the main button, thin on reading text and small buttons, where a thick one
blurs the letters. Cards are nearly opaque (94%), so the crowd never runs through their text, and
the round's line at the top sits on a dark pill.

## Type
Luckiest Guy for titles and numbers, Fredoka for text meant to be read. Both are in
`lillo_core/fonts/`, shared with Summandos. One scale, in `view/ui.gd`, sized for the 720-unit
base the phone draws at about 1.5 px a unit; no reading text goes under secondary text (checked
at 1080x2424 and 720x1280):

| Use | Font | Size |
|---|---|---|
| Screen titles (EL GRAN LLORÓN, ¡VICTORIA!) | Luckiest Guy | 64 |
| Round names, results | Luckiest Guy | 44 |
| Names on plates, money, the division | Luckiest Guy | 28 |
| Small titles (tags, chips, the plates' type counts, card ribbons and badges) | Luckiest Guy | 20 |
| Text | Fredoka | 24 |
| Secondary text, the smallest reading text (card subtitles, plate lines) | Fredoka | 21 |
| Buttons | Fredoka | 20, the main one 30 |

## Screens
- **Home:** division, titles, Grandes Llorones, finals won against each friend, and the nemesis
  ("Fabio te ha eliminado 3 veces. Revancha."). Buttons: Torneo, the week's Jornada (a gold
  JORNADA NUEVA tag while this week's official run is unplayed), the jornada's table (with how many
  codes are in, and a gold line under the Jornada with the leader and the bottom of the week), and
  changing manager.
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
  - on the first tournament's first asalto, a walk-through in the reporter's place, one control
    at a time behind a pulsing gold frame (the others dimmed): the defenders' pair, one more
    defender to fuse, then ¡A la arena!; SALTAR TUTORIAL ends it for good.
- **The fight:** the plates cut to face, name and hearts; ×2, ¡VAMOS!, Saltar, the momentum bar, and banners for clausulazos, injuries, the veda and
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
- There is no Gemini art (`docs/plans/league-cards-2.0.md` § 10).
- Portrait only.
