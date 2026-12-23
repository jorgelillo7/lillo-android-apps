# Summandos: art pass

Status: **shipped**; kept for the reasoning. "Today" below is the game before the pass.

Bring Sumandos up to the look of the crowd-runner ads on Android, with our own art and no ads:
a squad you can read as little soldiers, gates that look like objects on a bridge, a world around
the track, a boss you notice, and menus with key art instead of flat pills on a brown card.

## Today against the bar

The bar is the polished cartoon look of the genre's top games and their ads: a bright track over
water or grass with props along the sides, chunky glossy gates with big outlined numbers, a crowd of
clearly drawn little figures with a leader, hit flashes and a giant boss at the end, a title with
key art and big glossy buttons.

Seen on 2026-12-01 (upright, the store size, Spanish; every screen and the night palette):

- **Squad**: hundreds of crossbowmen washed in one teal read as a teal blob; faces, hoods and
  crossbows are lost at the run camera's distance. Only the leader shows a shape.
- **Track and world**: a flat beige wedge on an empty orange sky; nothing at the sides, no ground,
  no horizon props, so speed and depth do not read.
- **Gates**: flat translucent panels with the number floating over them; the far gates are a blur.
  In grown-up and Legend modes the expressions (`×(2²−1)`, `+(√81÷3)`) are pale text on a pale gold
  gate and can hardly be read: a readability fault, not only a looks one.
- **Enemies**: small purple skeletons far down the track; a wave reads as a purple smudge until it
  touches the squad. Hits have bolts but no impact flash or pop.
- **Boss**: a small purple figure in the distance with a thin bar under the HUD; it does not feel
  giant until it is on top of the squad.
- **HUD**: mode, level, soldiers and kills in small type at the top (about 12 px at 540 wide);
  no progress bar for the level.
- **Menus** (title, level map, settings, how to play, About, squad colour, result): yellow pills
  on a brown card over the sunset stripes, with the two mascots as small stickers in the bottom
  corners. Clean but flat; how to play is a wall of small text.
- **What already works**: the sunset palette and the night palette, the outline type, the numbers
  badge over the squad, confetti and stars on a win, the cast line-up (store), the colour-vision
  tested squad colours.

## Art style

Keep the game's identity (sunset sky, Luckiest Guy, teal squad against purple skeletons, KayKit
characters) and push it towards the glossy toy look of the genre:

- **Squad**: a brighter squad colour with a darker outline (inverted hull or a screen-space
  outline) so each soldier is a separate shape; heads slightly bigger for the crowd (scale on the
  instanced mesh, not new models). Leader with a flag or a ring.
- **World**: a bridge or a raised road over water (night: over a neon city glow), with low-poly
  CC0 props along both sides (trees, rocks, fences, flags) scrolling past; a horizon of hills.
  Props instanced, few draw calls.
- **Gates**: a solid frame (two posts and a top bar, glossy) with the number on a big outlined
  sign on the top bar; the panel tinted by the gate's effect except in grown-up and Legend modes,
  where the sign is a dark plate with white text so expressions read.
- **Hits and boss**: a white flash and a small pop of bone bits per hit (throttled like the crunch
  sound), a shockwave ring when the boss lands a blow, the boss walking in from far away at full
  size with a name plate; a fat boss health bar with its portrait.
- **2D**: Gemini-drawn key art in the same toy style (the squad charging the boss on the bridge)
  for the title screen and the store feature graphic; illustrated frames for the cards (wood and
  gold like a game board, not flat brown); illustrated icons for the rank buttons (recruit badge
  to legend crown) and on how to play's sections, so the text can shrink.

Original pieces only: no look, character or layout lifted from Count Masters, Mob Control or any
other crowd runner.

## Screens

| Screen | Amateur today | Change |
|---|---|---|
| Title | Flat pills, small mascots | Key art behind the title, glossy rank buttons with a badge each, the mascots bigger and animated |
| Level map | Flat grey tiles | Tiles as glossy buttons on a board, the next level pulsing, boss levels marked with the boss's portrait |
| Run | Blob crowd, bare track, flat gates | Outlined squad, bridge and props, framed gates with signs, bigger HUD with a level progress bar |
| Waves and hits | Purple smudge, no impacts | Brighter enemies with outline, hit flashes and bone pops |
| Boss | Small, thin bar | Walks in big, name plate, portrait bar, shockwave on each blow |
| Think! (grown-up, Legend) | Pale text on gold | Dark sign, white expression, the countdown on a ring |
| Result | Brown card | Illustrated frame, stars that land with a bounce, the squad cheering behind |
| Settings, About, colours, how to play | Brown card, small text | The illustrated frame; how to play in short sections with icons |
| Night palette | Neon track on navy | Same pieces lit for night (glowing gate signs, city glow under the bridge) |

## Constraints

- **Colours** live only in `game/palette.gd`, and any new squad, enemy, boss or track colour keeps
  the ΔE ≥ 19 colour-vision tests in `tests/test_palette.gd` passing.
- **Performance**: crowds of hundreds must stay smooth on a mid phone. Run `--mode=stress` after
  every shader, outline, prop or VFX change and compare the frame time with today's.
- **Engine profile**: particles, new image formats or physics may need a module back in
  `engine-profile.py` (the `slim-engine` skill); check the profile after each change.
- **Assets**: CC0 libraries and scripted pipelines only (the `designer` role: Blender and Gemini).
  The bought KayKit Skeletons EXTRA (Golem, Necromancer) never enters the repo, and the stand-ins
  a build without it uses must still look right.
- **Release**: from the Mac with `scripts/engine-release.sh`, after `tools/smoke_test.sh`; version
  bumped in `export_presets.cfg` and `project.godot`; store screenshots recaptured (phone and
  tablet, both languages) and the feature graphic redrawn with the key art.

## Weight

Today's APK is the baseline; props and 2D art are expected to add under 3 MB. Measured in the
release notes of the pass.
