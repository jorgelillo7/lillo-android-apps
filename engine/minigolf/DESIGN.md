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
| Rail body | `#FFF8EC` | `#F3E3D3` |
| Course stripe: Meadow / Coast / Sierra | `#22B8A7` / `#FF6F59` / `#8B6FE8` | same |
| Sand / ice / boost | `#FBE7B5` / `#CFEFFF` / `#FFD23F` | toned |
| Ink (text, outlines) | `#2B2540` | `#1C1830` |

The fairway is the brightest large surface and the ball the brightest small one. The course is
told by the rail's stripe; surfaces and every ball colour are checked against the fairway with
`LilloColours` under every kind of colour vision (`tests/test_palette.gd`).

## World

Everything is built from the hole's data at run time (`view/world.gd`), flat-shaded with vertex
colours, so a hole is three meshes plus its movers:

- **Islets**: the track's footprint grown 1.3 m and rounded, cut where the track is open to the
  sea (a boardwalk, a jump), each a grass top, a chalk band and a coral underside tapering to a
  wobbly point. A prop standing beyond the rim gets its own small islet.
- **Track**: cells at their heights, mown stripes by row, sand, ice, boost strips with chevrons,
  cliff faces where a level drops.
- **Rails**: white rounded rails with the course's stripe; interior walls in sandstone.
- **Obstacles**: bumpers as striped fairground drums, the turning bar of the windmill hole, the
  sliding gate; the lighthouse is a round obstacle in Coast 5.
- **Landmarks and props** (`_prop`): whitewashed windmill, striped lighthouse, bandstand, beach
  bar, parasols, buoys, a cable-car cabin in the Sierra, round and cone trees (some in blossom),
  palms, rocks and flowers.
- **Around**: a sea of clouds below that drifts, far islets with a tree, a hot-air balloon; one
  shadowed sun, a procedural sky in the look's colours.
- **Ball** white with the core's outline, a pulsing ring when it is ready to shoot, a squash on
  landings and hard rails; friends' ghosts are translucent balls of their colour with their name.

## Screens

The shared `LilloTheme` (Luckiest Guy titles, Fredoka for reading, buttons with a lip). The menu
stands over the day's first hole; the clock sits on a flag-shaped plate at the top, the biggest
thing on screen, never over the ball. Results, the table, pass and play and settings are cream
cards with an ink border. Avatars (`view/avatar.gd`) are drawn caricature types: the grandma with
her bun, the lifeguard's visor, the waiter's moustache, the cyclist's cap…

## Camera

`view/camera_rig.gd` has two modes. While a hole is played it **chases**: close behind and above
the ball, looking along the track towards the cup (on a bend, down the leg the ball is on), the
cup framed below the clock when it is near. It follows the ball's x and z (never a fall), turns
only while the ball rests and never during a drag; a drag pulls it a little out, a finger held
still pulls it out to the whole hole. The shot goes where the drawn line points on screen: the
drag is cast onto the ground at the ball, so the camera's tilt never bends it. Menus, cards and
"Calm camera" use the still **overview** of the whole hole, its length up the screen when upright
and across it sideways.

## Sound

`tools/generate_sounds.py` on the shared synthesiser: the putt (higher for a stronger shot), rail
knocks scaled by speed, bumpers, the countdown and "Go!", the cup's rattle and drop, a lip-out,
the splash, landings, medal jingles; a menu tune and a quicker one while playing.
