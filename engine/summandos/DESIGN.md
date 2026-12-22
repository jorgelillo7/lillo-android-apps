# Summandos: design

Cartoon, warm and loud, in the genre's language (big numbers, a crowd you can count, a boss)
with our own art. Colours live in `game/palette.gd`; change them there, nowhere else.

## Palettes

| | Sunset (default) | Night (Settings toggle) |
|---|---|---|
| Sky | `#FF8F6B` → `#FFD3A8` | `#070A1A` → `#26305E` |
| Squad | teal `#13A89E`, helmets `#0B5E58` | cyan `#22D3EE`, `#0E7490`; any squad colour shines a little (`squad_glow`) so the blue night light does not turn orange brown |
| Enemies | purple `#7B3FD1` | neon pink `#FF3D8B` |
| Boss | `#9B2FD1`, belly `#F2A6E0` | `#E11D74`, belly `#FFB3D1` |
| Accent (buttons, numbers, stars) | gold `#FFD23F` | `#FFD60A` |
| Hurt (soldiers a boss's blow eats) | red `#FF3B30` | `#FF5C5C` |
| Gain (the count after a gate that grows the squad; a loss flashes Hurt) | green `#7CFF6B` | `#9CFF57` |
| Outline | `#3A1C0E` | `#000000` |
| Gate frame (posts, balls, bar) | gold `#FFC83D` | `#FFD60A` |
| Gate signs: grows / shrinks / grown-up | `#0C807A` / `#6A2FC0` / `#2A1838` with a gold rim | `#0B6F86` / `#9C1652` / `#0B0E24`, cyan rim |
| River | `#38B6E8` → `#1F7FC4`, shine `#E6FAFF` | `#0D1A4A` → `#070C2A`, neon shine `#3FE6FF`, pink city glow under the bridge |
| Banks | grass `#7CC65A`, lip `#4E9A3C` | `#3A4C96`, lip `#24306A`, props tinted `#8490CC` |
| Bridge | rail `#8A5634`, deck and pillars `#6B4430` | glowing cyan rail, `#1A2050` |

Squad against enemies is teal against purple: told apart with red–green colour blindness, and
unlike the red-and-blue of the games this genre is known for.

**Squad colour** (Settings → Squad colour): the palette's own, sky `#38BDF8`, orange `#FF8A1F`, lime
`#A3E635` or white `#F2F2F7`. Each keeps a colour difference of ΔE ≥ 19 from both palettes'
enemies, boss and track with normal vision and simulated protanopia, deuteranopia and tritanopia
(`tests/test_palette.gd`, `LilloColours`). Rejected for failing it: blue, red, pink, yellow, navy,
black. Models are repainted with `LilloMaterials.team`, which keeps the texture's shading and
takes the hue from the squad colour; faces and hands keep their skin tone, and what faces up
(hoods, shoulders) is painted lighter, so a crowd seen from the chase camera splits into soldiers.
The crowd's soldiers also have heads 15 % bigger (baked into their poses), bodies painted darker
than their hoods from the neck down, a brighter rim and a thicker outline, so each row of hoods
stands apart from the next; the leader gets the same head and tones. None of it adds a draw call or a triangle.

## Type

Luckiest Guy for titles, buttons and numbers, white with a dark outline; numbers over the squad in
gold on a badge. Fredoka at a medium weight for text meant to be read (the About card's names and
licences), since Luckiest Guy is capitals only. Gate signs use Fredoka bold in white with a dark
outline: its lowercase x never reads as ×, and the signs it lacks (√, most superscripts) come from
Godot's own font.

## Characters

- In the run: KayKit's CC0 hooded crossbowmen as the squad (in the squad colour, outlined, the
  leader a size bigger on a glowing gold ring), running between waves
  and aiming and shooting bolts while a wave is in range; skeletons as the enemies (purple,
  painted a third brighter and outlined, so a wave reads from afar). A boss every fifth level, climbing to each rank's strongest
  (Recruit and Soldier: minion, rogue, warrior, mage, Golem, Necromancer; Captain: rogue, warrior,
  mage, Golem, Necromancer, dragon; Legend: Necromancer, dragon; endless: minion, warrior, mage,
  Golem, Necromancer, dragon, then round again) in six boss colours, each boss bigger than the
  last up to the ninth's size (endless level 45) and the Golem a third bigger again; the mage, the Necromancer and the dragon throw fireballs. The Golem and Necromancer
  come from a bought pack (KayKit Skeletons EXTRA); a build without it draws the warrior and the
  mage in their place, with the same fight (`SummandosModels.STAND_INS`). No two bosses of a rank, nor of the endless run's first 36, share both
  model and colour (`SummandosLevel.boss_look`). Boss colours keep ΔE ≥ 19 from every squad
  colour and both tracks for every kind of colour vision (tests). Each boss has a name (texts `boss_names`; a stand-in takes its own with "II"). The top boss is Alanegra (Duskwing), a winged dragon with glowing amber eyes that flies in, rears up to bite and breathes fireballs: Quaternius' CC0 dragon, made game-ready by `tools/blender/boss.py` (grey atlas for the repaint, eyes on the head bone, smooth normals, flying and bite clips) and committed in `assets/bosses/`, so every build has it. Crowds step through four baked poses per clip, kept at 20 % of the model's triangles so their
  outline costs no more than the plain crowds did;
  the leader and the boss play the full animation. Without the models the game falls back to its
  own toon figures (`LilloFigure`) with a horned monster boss.
- The menu's top-left corner holds the daily level's button, "new today!" under it until that day's
  level is won, then the day's stars and the days won (or the days in a row), and the Practice button.
  The skull in the other corner opens the bosses' page: portraits in gold-lettered rows, silhouettes for those to come.
- The squad's leader can be the crossbowman or, earned with stars, the barbarian (30), the knight (90)
  or the mage (180) from the same KayKit Adventurers pack, in the squad colour with the same head and
  tones; the crowd stays crossbowmen. He strikes or casts while the squad shoots.
- Credits for every third-party piece are on the About card (Settings → About).
- In the menus and the level map: the crossbowman cheering bottom-left in the player's squad
  colour, and the next boss of the chosen mode bottom-right in its combat stance
  (`LilloModelStage`, drawn at the screen's own resolution with multisampling), both outlined
  and the crossbowman in the leader's two tones; up close they are drawn on both sides (the cape's
  inside is cloth, not outline), their outline only round their edges, 2 layout pixels thick at any
  size, and the crossbow in its own wood and metal; without the models, the drawn soldier and monster (`LilloSticker`); upright they shrink a little when needed so their heads keep clear of the menu's last button, and on a screen too short for that (a tablet upright) they stand smaller in the margins beside the menu.

## World

The chase camera films a small squad from lower and nearer, so five soldiers fill the frame as
hundreds do, and glides back to its full height as the squad grows (full from 60 soldiers;
`SummandosWorld.CLOSE_RIG`), upright only: sideways the full rig already fills the short screen.
A boss fight's camera is worked out from the full rig. Far gate signs grow to 1.9 times and rise
1.6 m upright, so the next row reads over the one in front on a small phone; sideways they keep
1.6 times and 1 m, clear of the HUD.

The first play of Recruit level 1 shows a hint in the sky under the HUD (sideways, over the left
bank): a line of text over a fingertip sliding towards the better gate, then towards the first
wave's lane (`SummandosHint`, `SummandosTutorial`).

The track is a wooden bridge over a river: a deck with a rail on posts each side and stone
pillars in the water, grassy banks beyond with KayKit Medieval Hexagon props (trees, rocks, flags,
tents, barrels, water lilies; CC0, picked and joined by `tools/blender/props.py` into
`assets/props/props.glb`), wooded hills on the horizon and depth fog in the sky's colour, so props
appearing far ahead never pop. Props repeat in 48 m tiles that follow the camera, each kind one
MultiMesh (`SummandosScenery`). At night the same pieces are tinted blue, the rail glows cyan and
the water glows pink under the bridge.

## 2D art

Drawn by Gemini through `tools/art/illustrations.py`, one style anchored on the key art (every
other piece is drawn with it as reference; prompts kept in `tools/art/prompts/`): the key art
(title screen), its wide version (`store/feature-art.png`, the feature graphic), the cards' wood
and gold frame (`LilloTheme.card_frame`, a 9-slice), a badge per rank button and an icon per How
to play section. Original characters only: the crossbowmen and skeletons of the game.

## Screens

- **Menu**: the key art at the top (beside the menu sideways, tinted at night) fading into the
  sky, the title breathing over it and the four rank buttons (Recruit, Soldier, Captain, Legend)
  plus Endless, glossy, each with its badge and its operations in small type underneath. Three quiet round icons
  top-right: a "?" with the How to play card, a speaker that mutes or unmutes everything, and a gear that
  opens **Settings** (sound, music, vibration, night mode, squad colour, About). Where the title
  would meet those icons (a tablet sideways), the menu moves down under them, and the title
  narrows only if there is no room to move. The performance
  test is only a command-line option (`--mode=stress`).
- **About**: the name and version, one block per credit (side by side when sideways) (what, who, licence and a tappable link),
  and the no-ads line. The bought pack (KayKit Skeletons EXTRA) gets its own line when its models
  are in the build.
- **Level map**: rays, clouds and hills; glossy tiles of 3 columns upright and 5 sideways, stars
  in a tab, padlocks on locked levels, the boss's portrait on every fifth level and the next level
  to play pulsing; arrows, swipe and page dots; back bottom-left.
- **Run**: the chase camera over the bridge. Each gate is a glossy gold frame (two posts with a
  ball on each and a bar) holding a big rounded sign with the operation, and the equation under it
  when there is one, in white; under the sign a translucent panel and its half of the track
  painted teal when the gate keeps or grows the squad and purple when it shrinks it. In grown-up
  and Legend modes every panel is the same gold so the colour gives nothing away, and the sign is a
  dark plate with a gold rim. The two gates of a row read as two options by their frames and signs
  even when they share a colour. The gate the squad is heading through lights up and grows as it
  nears, the other dims. Far signs are drawn bigger (up to 1.9 times from 48 m upright, 1.6 sideways, full size within
  16 m), pushed apart and lifted, so the next rows can be read before they are close. Waves come down a lane and bolts fly to it, so the squad has to stand in
  front of a wave to hurt it; each hit flashes white and pops bone bits (at most one every 80 ms,
  the crunch sound at most one every 60 ms). Numbers rise when a gate is taken. At the top: the mode and level, the counts
  in big type and a gold bar for how far into the level the squad is; "Think!" counts down in the
  top-left corner, clear of the gates, beside a ring that empties. A boss shows from 150 m away,
  walking in at full size with its name over its head; once it is near, the name moves to the
  boss bar under the counts (its portrait in a round frame, its name, a fat bar in its colour). While it fights, the camera
  moves back and tilts up just enough to keep the whole boss on screen under the HUD (the dragon,
  drawn a little smaller than its nominal height, stands back by its reach). It
  strikes as it reaches the squad and then every second: it lunges (swinging its weapon when the
  model has the clip; the bought Golem and Necromancer only lunge), a shockwave spreads over the
  deck, the camera shakes and what it ate rises in red over the squad's count. While a boss is on the squad the count moves out of its way (upright down over the crowd, sideways beside the boss), so neither number is ever drawn on the boss. The mage, the Necromancer and the dragon throw
  fireballs at where the squad stands, over a red ring on the track; moving out of the ring dodges
  them. Weapons go by name and model (Kenney Blaster Kit): a pair of pistols ×2, a bazooka ×3,
  turning on their crate, with thicker bolts; once taken, the weapon turns in a badge top-right
  with its name.
- **Result**: the illustrated card: on a win a crossbowman cheers on its top edge (upright), the
  mode and level, then the stars landing with a bounce and confetti.
- **Cards** (result, pause, settings, About, squad colour, How to play): the wood and gold frame;
  How to play has an icon beside each section (the gate, aim, boss and stars icons, then each
  rank's badge).

## Expert

Ten levels for the very keen: every gate is a two-step sum, every gate pauses for 5 seconds, gates
are all gold, and taking the worse gate ends the level on the spot with "Wrong gate! +(2³+9)
left 26 soldiers and ×(√100÷2) left 45." Random choices never win one (balance report).

## Sound

Every effect is synthesised by `tools/generate_sounds.py` (nothing sampled): a pop on every button,
a rising arpeggio through a gate that adds (higher for a bigger gain) and a falling one through a
gate that takes, soft crossbow ticks while shooting, bone crunches on hits (throttled, never more
than one every 60 ms), a ticking countdown while thinking (sharper in the last three seconds), a
low boom and a buzz when the boss wakes, a fanfare or a fall at the end, a ding per star. Two
chiptune loops, calm for the menus and faster for the run, stand in until CC0 music is chosen.
Sound, music and vibration each have a switch in Settings, saved, and the corner speaker mutes
both sound and music at once; music pauses with the app.

## Icon

A cheering crossbowman of the squad, teal hood up, beside a big glossy golden plus, on the sunset
sky with soft rays: the subject is drawn by Gemini in the key art's style
(`tools/art/illustrations.py icon-art`, kept as `store/icon-art.png`) and laid out by
`tools/generate_icon.py`; the monochrome layer is its silhouette with the dark lines cut out.
Checked at 48–144 px on light and dark wallpapers, round and squircle masks and monochrome
(`scripts/engine_icon_preview.py`) before every release.
