# Skins

Neutral 9-slice skins for any game's menus: grey bodies under a near-black outline, so one set
serves every palette. `make_skins.py` draws them all (`.venv/bin/python
engine/core/addons/lillo_core/ui/skins/make_skins.py`, `--preview DIR colour...` for tinted
samples); regenerate rather than edit the PNGs.

Each skin is a body to tint and, beside it, a `_shine` overlay that stays white. Tinting multiplies
(`StyleBoxTexture.modulate_color`, or `modulate`), so a tinted body can never be lighter than its
colour: the shine is what gives the glossy highlight. A Button draws one stylebox per state, so either bake
the two into one texture per colour at load time (multiply the body by the colour, blend the shine
over it, cache by colour) and use that untinted, or write a `StyleBox` whose `_draw` adds both nine
patches (`RenderingServer.canvas_item_add_nine_patch`, the body with the colour as modulate, the
shine with white). Tint alone works too, with a flatter highlight.

Sizes are 1x of a 720-wide layout. `StyleBoxTexture` has no texture scale: its margins are drawn
at their texture size in the layout's units, so these files keep the corners at their designed size
in the game's base coordinates (a 1080-wide phone scales them 1.5x, slightly soft).
`make_skins.py` checks that every curve sits inside its margins.

| Skin | Size | Margins (left, top, right, bottom) | Use |
|---|---|---|---|
| `button` | 96x72 | 26, 17, 26, 20 | A chunky button, normal state. Minimum height 37. |
| `button_pressed` | 96x72 | 26, 17, 26, 20 | Pressed: same size, body 4 px lower, lip flattened. Add 4 to the content's top margin. |
| `panel` | 160x160 | 44, 44, 44, 44 | A menu card. Content margins about 28. |
| `ribbon` | 200x84 | 52, 14, 52, 34 | A heading ribbon with tails; stretch it sideways, keep it 84 high. Text centred on the front band (top 60 px). |
| `bar` | 40x22 | 11, 0, 11, 0 | A pill for stat and progress bars (`ProgressBar` fill and background); stretch sideways. |

Content margins for `button`: left and right 20, top 8, bottom 14 (the lip). Disabled: tint the
body with a dimmer colour, no new art.
