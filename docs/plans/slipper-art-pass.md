# Slipper art pass

Status: **shipped**; kept for the reasoning. "Today" below is the game before the pass.

How to lift "¿Te pilla la chancla?" (`apps/slipper`) to the look of the casual game ads on
Android, the bar League Cards 2.0.6 reached: characters with personality, a full screen, juicy
hits. Two style samples are in [`apps/slipper/tools/art/drafts/`](../../apps/slipper/tools/art/drafts/).

## Today

- **Sprites** are character grids in `app/src/main/assets/sprites.txt` (palette plus one character
  per pixel). The kid is 12×16, grandma about 16×20, the slipper 10×6, furniture 12–24 px.
  `PixelSprite` (`ui/game/PixelArt.kt`) turns each into runs of one colour and `GameScene` draws
  them as rectangles on a `Canvas` at an integer pixel size. Slipper skins are palette swaps on
  exact ARGB values (`SkinColors`). `tools/sprites.py` reads the same file for the launcher icon
  (`generate_icon.py`) and the store graphics.
- **Backdrop** (`drawRoom`, `drawTiles`) is flat code: cream wall, blue and white tiles, a
  terracotta floor, small windows, shelf, cabinet and lamps.
- **Effects**: squash on landing, screen shake, a few square bursts, `+30` and "Close one!" pops on
  a translucent bubble, a red `!` over grandma.
- **UI**: Material buttons, the Figtree title in red text, emoji as icons (🔊 📅 🏆 🎉 🔒).

## What reads as amateur next to the ads

1. **The characters are too small to act.** At 12×16 the kid has no expression; grandma is a
   purple box with a white square. Ads sell the game on faces: her fury, his panic.
2. **One pixel style, three densities.** Sprites, the HUD's smooth rounded panels and the emoji
   come from different worlds.
3. **Empty screen.** Upright, the top ~40% of the run is a bare cream wall above a thin strip of
   play; the result screen has a large blank top.
4. **Flat shading.** One fill and one shadow per material, no highlight, a 1-px outline: nothing
   is glossy or chunky.
5. **Weak hits.** Being struck by a slipper is a few square pixels; the ads' versions have stars,
   flash, a big squash and a slow-motion beat.
6. **No logo.** The title is text; the icon is the best piece of art in the game and nothing on
   screen matches it.

## Keep pixel art, at a higher resolution

Pixel art stays: it is in the name of the look (README, DESIGN, store copy), `sprites.txt` is the
single source for the app, the icon and the store graphics, skins are palette swaps, and DESIGN
asks for integer pixel sizes. The ads' qualities (chunky outlines, bold flat colour with soft
shading, glossy highlights) all exist in "HD pixel art": characters 2.5× taller (about 36–48 px),
a 2-px dark outline, three tones plus a highlight per material, big heads (head about 45% of the
height).

A hybrid (illustrated characters, pixel world, or the reverse) is ruled out: one style per game.
Illustrated cartoon throughout would mean bitmaps per skin and per frame, a new icon and store set
and losing the game's identity, for a small gain over HD pixel.

`docs/plans/slipper.md` says the sprites were drawn by hand, "no AI". This pass changes that only
for **drafting**: Gemini draws a concept, a committed script snaps it to the grid and the palette,
and the result lands in `sprites.txt`, where it is reviewed and touched up like any hand-drawn
sprite. Record the change in `docs/decisions.md` when the pass starts.

### Pipeline

1. `scripts/gemini_image.py OUT.png "<style paragraph> + <piece>" --transparent --ref
   apps/slipper/tools/art/drafts/grandma.png` (the approved anchor; the default green key: magenta would
   eat the purple dress and the pink skins). Each prompt is committed beside its draft
   (`apps/slipper/tools/art/drafts/<piece>.prompt.txt`), so a piece can be redrawn alike.
2. `apps/slipper/tools/art/snap_sprite.py IN.png NAME --height 44`: trims, downsamples with nearest
   on the detected pixel grid, quantizes to the `sprites.txt` palette (adding named entries for
   new tones), and writes the `sprite NAME … end` block. Anything recoloured at run time (the
   slipper's red, shadow and strap; the window's sky) keeps its exact palette keys.
3. Fix stray pixels by hand in `sprites.txt`, re-run the screenshot tests and look at them large.

### What Compose needs

- **Moving and recoloured sprites** stay in `sprites.txt`, drawn by `PixelSprite` as rectangles: no
  format change, skins keep working. At 44 px a sprite is a few hundred runs; if a frame gets slow,
  cache each sprite once into an `ImageBitmap` and `drawImage` it with `FilterQuality.None`.
- **One-off art** (logo, result-screen poster, parallax layers) can be bitmaps: lossless WebP in
  `res/drawable-nodpi/`, loaded with `ImageBitmap.imageResource` and drawn with
  `drawImage(..., filterQuality = FilterQuality.None)` at an integer scale, so pixels stay sharp.
- **UI icons** (sound, calendar, lock, trophy) as pixel `ImageVector`s or small WebPs; never emoji.
- **Launcher icon** stays generated from `sprites.txt` by `tools/generate_icon.py` (adaptive
  foreground and background, 432 px viewport).

## Pieces, ranked

| # | Piece | How | Where | Budget |
|---|---|---|---|---|
| 1 | **Grandma** at ~44 px: run ×2, throw, catch (arms up, triumphant), plus a furious face for the warning | Gemini concept (anchor), `snap_sprite.py`, hand touch-up | `sprites.txt` `grandma_*`; `drawGrandma` | ≤ 48×48 per frame, ≤ 24 colours shared palette |
| 2 | **The kid** at ~40 px: run ×4, jump up, fall, land, stumble, caught | Same, `--ref` grandma | `kid_*`; `drawKid` | ≤ 40×44 per frame |
| 3 | **The slipper** at ~20 px: flying ×4 spin frames, landed; skins stay palette swaps | Same | `slipper`, `slipper_spin_*`; `drawSlippers`, home skin picker | ≤ 24×14, 4 frames |
| 4 | **Juice, drawn in code**: hit stars and a white flash when struck, dust puffs on run and land, croqueta sparkle and +1 fly-to-counter, a slipper motion trail, a 120 ms slow-down on a close one, bigger squash and stretch | Code in `GameScene.drawEffects`, pixel-aligned shapes | `GameScene` | no assets |
| 5 | **Fuller backdrop**: taller wall dressing (framed family photos, plates, a calendar, fridge, curtains), a ceiling cornice, a parallax back wall at half speed, and an upright layout that does not leave the top 40% bare | New sprites in `sprites.txt` via the pipeline; layout in `drawRoom` | `drawRoom`, `drawTiles` | each ≤ 32×32; no change at night beyond the look |
| 6 | **Croqueta and power-ups** redrawn at 2×: glossy croqueta, sandwich, skates; a glow ring for picked-up power | Pipeline | `croqueta`, `sandwich`, `skates` | ≤ 16×16 |
| 7 | **Title logo** "¿Te pilla la chancla?" in chunky pixel letters with a thick outline and the slipper as the accent, ES and EN | Gemini concept, snapped and cleaned to a WebP | Home header, result screen | ≤ 720×240 WebP, ≤ 40 KB each |
| 8 | **Pixel UI icons** replacing emoji (sound on/off, calendar, trophy, lock, party popper) and chunky buttons with a darker bottom edge | Drawn in code or snapped, as `ImageVector` | Home, result, about | 16×16 grid each |
| 9 | **Result poster**: grandma holding the kid by the ear for "She got you!", the kid escaping for a record | Pipeline at ~64 px, one-off | Result screen top | ≤ 96×64 |
| 10 | **Launcher icon** regenerated from the new grandma and slipper (adaptive, monochrome, Play 512) | `tools/generate_icon.py` (unchanged pipeline) | `res/mipmap-*`, `store/play-icon-512.png` | standard |
| 11 | **Store graphics**: feature graphic 1024×500 with the logo, grandma mid-throw and the kid fleeing; screenshots retaken with `tools/capture_store_screenshots.sh` | `generate_store_assets.py` from sprites and logo | `play/listings` | Play sizes |

Pieces 1–3 come first because everything else (icon, logo, posters, store) reuses them. Piece 4 is
the cheapest big win and needs no art.

## Checks for every piece

- Look at it large, then in the Roborazzi screenshots in both looks, upright and `+land`.
- Gemini's usual mistakes: mixed pixel sizes or anti-aliased edges (fake pixel art), a second
  slipper or an extra hand, stray text, a circle or frame behind the figure. Redraw and put the
  fix in the shared style paragraph.
- No real person's likeness, no brand on clothes or slippers.
- APK size: the whole pass should add under 150 KB.

## Samples

- [`drafts/grandma.png`](../../apps/slipper/tools/art/drafts/grandma.png): grandma mid-throw, the style anchor.
- [`drafts/slipper.png`](../../apps/slipper/tools/art/drafts/slipper.png): the slipper in flight, drawn with grandma
  as reference.

Both are concepts at the model's resolution; they become sprites only through `snap_sprite.py`.
