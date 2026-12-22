# Putt Dash: design

The look is a toy world of our own: low-poly, pastel and sunny, floating islets over a sea of
clouds (plan: [docs/plans/minigolf.md](../../docs/plans/minigolf.md) §4). Nothing of the
reference's art is used: no hexagon islands, no terracotta rails, no towers.

## Palettes

Every colour is in `game/palette.gd`, in two looks (Settings → Look):

| Role | Day | Dusk |
|---|---|---|
| Sky top / horizon | `#8FD3F4` / `#FDE9C9` | `#3B2F63` / `#F7A27A` |
| Fairway / mown stripe | `#7ED67A` / `#6CC96A` | `#4FA98A` / `#449A7E` |
| Islet grass / chalk band / coral underside | `#58B368` / `#F6E7C8` / `#E88F7A` | `#3C8C73` / `#D9B9A6` / `#A0527A` |
| Rail body / its outer side | `#FFF8EC` / `#E6D6C4` | `#F3E3D3` / `#DCC6BA` |
| Fairway's soft edge by a rail / islet's grass lip | `#5DB862` / `#6FC77A` | `#3D8F74` / `#4A9F82` |
| Ice sheen (glow) / cloud rim | `#F2FBFF` (0.1) / `#FFFFFF` | `#C9E9FF` (0.42) / `#FFE8DC` |
| Waterfall foam / dust puffs / ball's soft shadow | `#E9FAFF` / `#FFF3DD` / `#2B2540` | `#FFE3D8` / `#F3D9C6` / `#1C1830` |
| Course stripe: Meadow / Coast / Sierra | `#22B8A7` / `#FF6F59` / `#8B6FE8` | same |
| Sand / ice / boost | `#FBE7B5` / `#CFEFFF` / `#FFD23F` | toned |
| Ink (text, outlines) | `#2B2540` | `#1C1830` |

The fairway is the brightest large surface and the ball the brightest small one. The course is
told by the rail's stripe; surfaces and every ball colour are checked against the fairway with
`LilloColours` under every kind of colour vision (`tests/test_palette.gd`).

**Night** is a third look only a night twist brings (`MinigolfPalette.night()`): a navy sky
(`#1A2250` deep, `#3B4677` clouds), dark teal grass, the ball and cup lit by a warm glow
(`#FFE7A3`) and a light over the cup; an edge with no rail is lit with that glow, so a drop
reads in the dark. It passes the same checks as the other two. An **icy** day frosts the grass
45 % towards `ice_sheen` and scatters white glints on it.

**Twist tags.** Each twist has a drawn icon (`MinigolfUi.draw_twist_icon`: mirrored flags, a
snowflake, a target, a moon) on a gold-on-ink tag: on the menu, the round's card and its result.
Nothing on the game's own cards is smaller than 24 px (`CARD_SMALLEST`, held by `test_no_card_of_the_game_has_text_under_24_px`), and How to play's and the About card, which come from the core, are set at 24 px or more (`test_no_text_on_the_about_or_help_card_is_under_24_px`; the card may shrink to fit a short screen); the note "No medals or bests today" is
28 px in the coral's dark lip. The How to play card is opaque ink.

**Lighthouse beam.** Added light (`view/beam.gdshader`: additive, no depth write, no fog) that
fades from the lamp; an alpha-blended cone drew as a solid wedge over the sky and clouds.

**Cosmetics.** A ball id is colour + 16 × pattern (plain, band, dots, halves), the pattern in
`BALL_TRIMS` (red on the white ball, white on the others) drawn by `view/ball.gdshader` and the
ghosts' shader; the ball rolls so the pattern shows the spin. Trails: the ball's colour, sparkle
(white to gold), rainbow and comet (cream to red), drawn by `LilloRibbonTrail`. Flags: a cloth
and a band near the pole (`FLAG_CLOTHS`, `FLAG_BANDS`): red, meadow teal, coast coral, sierra
violet, gold. An earned trail is drawn wider and stronger than the plain one. The locker draws
them flat in 88 px squares (`MinigolfUi.draw_ball`, `draw_trail`, `draw_flag`; sparkle as glints,
comet as one flame), puts on what is tapped and gives each padlock's progress; a "New!" card shows
what a result unlocked, and a coral dot marks the gear until the locker is opened. The day's table
shows each friend's ball and the leader's flag.

## World

Everything is built from the hole's data at run time (`view/world.gd`), shaded with vertex
colours, so a hole is a handful of merged meshes (ground, rails, props, swaying foliage, water,
clouds) plus its movers and turning parts; no bought or downloaded models. The landmarks are
modelled in Blender by script (`tools/blender/landmarks.py`, glbs in `assets/landmarks/`): each
face carries a palette role (its material's name: `white`, `roof`, `stripe` for the course's
colour, `steel`…) and a shade, and `view/landmark_kit.gd` writes it into the same meshes in the
look's colours, smoothing normals only within a region the script marks, so towers are round and
boxes keep their edges:

- **Islets**: the track's footprint grown 2.8 m, rounded and given a pebble's wobbly rim, cut
  where the track is open to the sea (a boardwalk, a jump) but always solid under every cell: a
  grass top with a rounded lip, a chalk band, and an underside of faceted coral cones on a loose
  grid, short at the rim and long in the middle, so any outline tapers like a pebble. One or two
  waterfalls fall from a pool on the rim into the clouds (`view/water.gdshader`, still with
  "Calm camera"). Gentle grass mounds roll on the rim, never under the track or its rails. A prop
  standing beyond the rim gets its own small islet.
- **Track**: cells at their heights in half-metre tiles, mown bands a metre wide, the grass
  darkening softly towards a rail; sand, ice, boost strips with chevrons, cliff faces where a level
  drops. The tee is a mat in the course's colour. Ice is its own glossy mesh (`view/ice.gdshader`):
  faint streaks, a cold sheen at grazing angles that glows more at dusk so the warm sun never
  turns it grey.
- **Rails**: chunky bevelled beams. The face towards the play is exactly where the ball bounces;
  the body grows 0.3 m outwards off the track, darker on its outer side, with the course's stripe
  along the top and a post capping every end. Along a ramp a rail follows the slope. Interior
  walls, in sandstone, keep the size the ball meets on both sides.
- **Obstacles**: bumpers as striped fairground drums, the turning bar of the windmill hole, the
  sliding gate; the lighthouse is a round obstacle in Coast 5.
- **Landmarks and props** (`_prop`, `_landmark`): a whitewashed windmill with a stone band, a
  tail pole and four lattice sails that turn; a striped lighthouse with a dark gallery, a railing
  and a red dome, its lamp turning (a beam at dusk); a bandstand with steps, a balustrade and a
  striped onion roof; a beach bar under a pitched roof of palm thatch (layered rows of fronds with
  ragged leaf tips, a ridge bundle) and a striped awning over the counter, with stools, a lifebuoy
  and a surfboard; a fountain in blue-and-white tiles whose jet, crown and spill from the upper
  bowl are thin crossed ribbons of water in the waterfalls' shader (foam sliding down them, one
  mesh with the falls, so no extra draw call);
  parasols and the cloth roofs in cloth the sun shines through (light underneath), buoys, a
  cable car in the Sierra (a braced pylon on a plinth, a windowed cabin on its grip) whose cable
  runs straight away from the hole into the clouds. Each hole also gets its course's landmark on an
  islet of its own beyond the cup, off to one side so the flag stays clear, joined by a stone
  aqueduct when close (piers and arches with lighter voussoirs, repeated and scaled to the gap), so every hole has a silhouette. Props turn their fronts to the tee.
- **Dressing** (`_scatter`): trees (a round crown of faceted puffs, some in blossom), bushes,
  sandstone rock clusters and flowers scattered on the islet from the hole's id, palms on the
  Coast and snow-tipped pines in the Sierra; trees stand back from the rails and only flowers grow
  behind the tee and on the near side the overview looks over (which side sideways is chosen
  away from the hole's tall props), so nothing tall crowds a menu's foreground; a short fence on the rim in the Meadow and
  the Sierra.
- **Around**: a sea of clouds below that drifts: clusters of round puffs, each a quad facing the camera that
  `view/cloud.gdshader` shades as a sphere and gives a sphere's depth, so outlines stay round at any
  size for two triangles a puff (white tops, a soft shaded underside, a bright rim) floating on a pale
  blanket that fades into the fog, a few nearer ones for depth, far islets
  with a tree, a striped hot-air balloon; one shadowed sun, a procedural sky in the look's colours.
- **Motion**: crowns sway in the vertex shader (`view/foliage.gdshader`, the outline sways with
  them through the core's `sway.gdshaderinc`), sails and the lamp turn, waterfalls run, the flag
  waves, clouds drift, the balloon bobs. "Calm camera" stills all of it.
- **Ball** in the player's colour with the core's outline and a soft shadow under it that
  spreads as it flies, a pulsing ring when it is ready to shoot, a ribbon trail that grows with
  speed, a puff of dust where it is struck, a squash and a puff on landings and rail hits; the flag rattles on a lip-out and
  hops and spins when the ball drops, with a burst of stars, and a medal throws confetti in its
  colour from the cup. Friends' ghosts are glassy balls of their colour (`view/ghost.gdshader`: see-through in the middle, a bright rim), a little bigger than the ball (against the clock, the player's own best run in their own colour, "Your best"), with a short ribbon of their colour while they roll and their name above them in the same colour, running inwards by a screen edge and hidden under the HUD.

## Screens

The shared `LilloTheme` (Luckiest Guy titles, Fredoka for reading, buttons with a lip). The menu
stands over the day's first hole; the clock sits on a flag-shaped plate at the top, the biggest
thing on screen, never over the ball; the HUD grows up to 1.3 times on a tall phone
(`MinigolfUi.hud_scale`) and the plate beats with red digits while a medal is slipping. Results, the table, pass and play and settings are cream
cards with an ink border. Avatars (`view/avatar.gd`) are drawn caricature types: the grandma with
her bun, the lifeguard's visor, the waiter's moustache, the cyclist's cap…

## Camera

`view/camera_rig.gd` has two modes. While a hole is played it **chases**: close behind and above
the ball, looking along the track towards the cup (on a bend, down the leg the ball is on), the
cup framed below the clock when it is near. It follows the ball's x and z (never a fall), turns
only while the ball rests and never during a drag; a drag pulls it a little out, a finger held
still pulls it out to the whole hole. When something tall (the lighthouse) would stand between it
and a resting ball it turns a little, and while the ball rolls behind one it tilts up to look
over it. Upright it narrows its lens (44° across) and looks down at 62°, and
one rule frames it (`_fit_upright`): the ball sits at 84 % of the height (86 % with a rail just
behind it, never above 70 %), the look point never leaves the track's bounds, and the distance is
the closest at which the way ahead (the cup, or 8 m along a bend) and a view 3 m wide each side
fit, nearer if that would look past the track or show the rail behind the ball as more than a
thin edge, but never so near that the track's own sides touch the frame. The rail straight behind
the tee is drawn as a low curb (the ball still meets the full rail), so the tee view starts
clean. The shot goes where the drawn line points on screen: the
drag is cast onto the ground at the ball, so the camera's tilt never bends it. Menus, cards and
"Calm camera" use the still **overview** of the whole hole, its length up the screen when upright
and across it sideways. The overview also frames the hole's landmark whole on its islet: it tilts
up, slides its look point and pulls out the least it needs (a search in `camera_rig.gd`, cached per
hole and screen size) so the landmark sits clear of the clock, the hole's name and the back button,
while the track keeps its margins; the HUD's room is pinned by a test against the real layout.

## Sound

`tools/generate_sounds.py` on the shared synthesiser: the putt (higher for a stronger shot), rail
knocks scaled by speed, bumpers, the cup's rattle and drop, a lip-out,
the splash, landings, medal jingles; a menu tune and a quicker one while playing.
