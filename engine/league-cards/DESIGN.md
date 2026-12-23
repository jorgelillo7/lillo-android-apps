# El Gran Llorón: design

Colours are in `game/palette.gd`; `tests/test_palette.gd` checks them with `LilloColours` (core)
for every kind of colour vision and for text contrast, as the repo's guide (`docs/design.md`) asks
of every app. The game draws its own UI: white text always carries a dark outline, and fills
behind unoutlined text keep 4.5:1.

## Look
Simple, fun and professional, at the level of mobile game ads:
- **Glossy pieces from the core:** `LilloSkin` tints the 9-slice skins in
  `lillo_core/ui/skins/` (button, pressed button, panel, ribbon, bar), each a grey body with a
  white shine baked over it.
- **Buttons:** the main action brand orange `e0662f`; quiet actions in pairs (Mi equipo / Inicio,
  Nuevo torneo / Cambiar mánager, Sonido / Acerca de) in `UI.PANEL` lightened, and the lone way back or out (VOLVER,
  INICIO, Me rindo) in `Palette.SECONDARY` `3d3756`; the team screen's VOLVER, its only action, is
  the main orange. On the home the two modes, TORNEO and 2 JUGADORES, are identical in size, colour and
  face; the small actions sit below in a row of equal buttons.
- **Panels:** deep navy `211c3a`, nearly opaque so the crowd never runs through text, topped by
  a ribbon: orange on the pack and the manager picker, gold on the bracket and the team.
- **Title:** the crying ball over a drawn banner (`assets/ui/title-banner.png`, no text in it);
  "EL GRAN LLORÓN" and "PENALTIS" are labels laid on it.
- **Stat chart** (`LilloStatChart`, core): one row per stat with its drawn icon
  (`assets/ui/stat-*.png`), the player's bar in gold over the rival's in red, ticks on the 1-6
  scale, and the gain of a marked card in green `5fd86b`, written "now → then".
- **The aim:** a thin gold circle as wide as the shot's spread, with four ticks that show past the
  finger; red where it leaves the goal, dimmed after the strike, and a white dot where the ball
  crossed. It is drawn over the keeper and the net, and dim where a lift would not shoot.
- **The hand:** the chosen shooter raised and bright, the others a shade darker, and only those already
  used faded.
- **Manager picker:** face, name in white and the trick under it in gold.
- **Cards:** the drawn character, the rarity on the edge (cantera grey, plata silver, oro gold,
  leyenda lilac) and its numbers.
- **Upright and sideways:** sideways the home splits into title left and buttons right, and the
  pack puts the cards beside the chart, with the marked card's trick under it.

## Kits
Each seat plays in its colour; the dark tone fills the buttons behind white text:

  | Seat | Home | Dark tone and fill |
  |---|---|---|
  | ManuPodcast | salmon `f39679` | `57362c` |
  | LlorosFabio | pink `e86f9c` | `a24e6d` |
  | ExcelLucen | green `4cc38a` | `1d4a34` |
  | PabloChanchus | teal `2ec4b6` | `114742` |
  | RubenTodoONada | gold `e5b33e` | `453613` |
  | NostraJavi | blue `53bdeb` | `204859` |
  | LilloGafe | light green `7ad06b` | `294724` |
  | El Invitado | white `f2f2f2` | `5c5c5c` |

- On the penalty spot the shooter wears the home kit, except ManuPodcast, whose salmon reads as
  bare skin on the model and who plays in the dark tone (`Palette.shirt`, `SKIN_LIKE_KITS`). The
  keeper wears a tone of the team's shirt colour, darkened when it is light and lightened when it
  is dark; when that tone looks like the shooter's shirt to anyone, the other tone or the shirt
  colour itself (`Palette.keeper_shirt`, held by `test_palette.gd` for every pair).
- The pitch is a darker green (`2f7d3c` / `38893f`), so every home kit stands out on it.

## The players and the crowd
Footballers from Kenney's Animated Characters (CC0), committed in `assets/players/` with their
licence, in a kit drawn by `tools/generate_kit.py` on Kenney's skater skin and coloured per team
by `view/kit.gdshader`.
- **The kick** is keyed on the idle pose in `tools/blender/clips.py` (thigh back, through and up),
  baked into `football.glb`; `view/models.gd` times it (`KICK_CONTACT`), checked by
  `test_footballer.gd`.
- **The crowd** is the same body baked into poses and drawn as a MultiMesh. Each fan takes its own
  skin tone (six), hair colour (seven) and height from a hash of where it stands, and a share of
  them long hair: boxes on the head bone (`Models.add_long_hair`) the shader folds away on the
  rest. `look_mask.png` marks the skin and the hair the shader recolours.
- **The ball** is a 32-panel football (`ball.png`, drawn per texel from the truncated
  icosahedron), sitting on a flat penalty spot.

## The stadium
A stadium at night from `assets/stadium/` (built by `tools/blender/stadium_pack.py`): stands all
round, floodlights, LED boards, the royal box with the crying cup, and the penalty end the camera
looks at from behind the ball.

## Sound
Every sound is ours, synthesised by `tools/generate_sounds.py` with the core's `lillo_sfx.py` and
played through `LilloAudio`: soft sine and triangle tones, a thump per kick, the whistle at the
start and end, a click for every button. The ball landing has four: the sparkle for a goal, a low
thump for a save, and the falling note, high for the post and low for a miss (`LANDS` in
`view/penalty_view.gd`).

## Type
Luckiest Guy for titles, numbers and big buttons; Fredoka at weight 600 (`UI.BODY_BOLD`) for text
and small buttons. One scale, in `view/ui.gd`, sized for the 720-unit base the phone draws at
about 1.5 px a unit:

| Use | Font | Size |
|---|---|---|
| Screen titles (¡CAMPEÓN!, ELIMINADO) | Luckiest Guy | 64 |
| Results | Luckiest Guy | 44 |
| Ribbons, names | Luckiest Guy | 28 |
| Small titles, tags | Luckiest Guy | 20 |
| Text | Fredoka | 24 |
| Secondary text, the smallest reading text | Fredoka | 21 |
| Buttons | Fredoka 20, the main ones Luckiest Guy 30 |
| Card faces (pack, team, hand) | Fredoka 15-17, names Luckiest Guy 12-20, shrunk to fit (`UI.fit_size`) |

Card faces are the one deliberate exception to the 21-unit floor: a card is a picture read at a
glance, and five must fit across an upright phone. Look at them at full size (1080x1920) before an
upload, as OPERATIONS says.

**Names.** Managers are one PascalCase word (ManuPodcast, ExcelLucen, RubenTodoONada); the guest
is El Invitado; other cards are in Spanish title case (El Muro, El del Filial). How a name is drawn
follows the face, through `UI.shown`: Luckiest Guy writes it in capitals (card faces, scoreboard,
ribbons, the end card, the player's own bracket match, big buttons, the pack's stat chart) and
Fredoka keeps the stored form (sentences, tips, the home's status line, the other bracket matches,
small buttons such as the manager picker).
