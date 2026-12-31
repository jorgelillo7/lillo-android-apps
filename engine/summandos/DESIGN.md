# Summandos: design

The game happens on a child's desk: a squad of pencils runs along a ruler laid across an open
notebook, against blots of ink, with a boss out of the pencil case at the end. Toys with thick outlines
and flat colour in the run; paper, crayon and stickers on the screens. Everything is our own, made by
scripts. Colours live in `game/palette.gd`; change them there, nowhere else.

## Palettes

| | Day (`sunset`, default) | Night (Settings toggle) |
|---|---|---|
| Squad | teal `#13A89E`, dark `#0B5E58` | cyan `#22D3EE`, `#0E7490`; any squad colour shines a little (`squad_glow`) so the blue light does not turn orange brown |
| Enemies | purple ink `#46208F` | `#A63DF0` |
| Ruler | wood `#DDB27C`, brown engraving; steel under an orange squad | dark violet `#3B3152`, pale engraving |
| Pages, one after another | sky blue, yellow, green, pink | the same four, dark |
| Accent (numbers, stars) | gold `#FFD23F` | `#FFD60A` |
| Hurt (soldiers a boss's blow eats, a gate that shrinks) | red `#FF3B30` | `#FF5C5C` |
| Gain (the count after a gate that grows the squad) | green `#7CFF6B` | `#9CFF57` |
| Outline | `#3A1C0E` | `#000000` |
| Gate boards: grows / shrinks / grown-up | `#0C807A` / `#6A2FC0` / `#2A1838` | `#0B6F86` / `#9C1652` / `#0B0E24` |
| Writing on paper | ink `#27306B` | the same, on paper dimmed by the light |

**Squad colour** (Settings → Squad colour): the palette's own, sky `#38BDF8`, orange `#FF8A1F`, lime
`#A3E635` or white `#F2F2F7`. Each keeps a colour difference of ΔE ≥ 19 from the ink and the ruler of
both palettes with normal vision and simulated protanopia, deuteranopia and tritanopia (tests,
`LilloColours`). Blue, red, pink, yellow, navy and black fail it. Shots and their streaks take the
squad's colour. The crayons that hold the ruler keep to strong blues, greens, reds and yellows: a pale or
pink one reads as something else (test).

## Type

Luckiest Guy for titles, buttons and numbers; Fredoka at a medium weight for text meant to be read.
Over the scene letters are white or gold with a dark outline; on paper they are ink without one. Gate
boards use Fredoka bold in white with a dark outline: its lowercase x never reads as ×, and the signs it
lacks (√, most superscripts) come from Godot's own font. The title is letters cut out of coloured paper
(`view/letters.gd`).

## Characters

- **The squad**: stubby pencils with a face, hands and feet, a sharpened tip in the squad's colour and
  a rubber at the bottom, designed for the chase camera, which sees their backs and tips. Up to 1,600 are drawn, in
  a loose round crowd that covers more ground the more they are while each gets smaller; past 180
  only the front rows carry a weapon and the rest are a simpler mesh. At most 1,400 triangles a soldier
  up close and 240 in a big crowd, one material and its outline.
- **The leader** is half as big again, on a glowing gold ring. The stars earn him a
  rubber band with a feather (30), a hat of folded newspaper (90) or a card cone with stars (180).
- **The enemies**: ink blots with eyes, at most 350 triangles, that burst into drops and leave a splat
  that fades. A wave in reach is drawn nearer than it is, so the fight is seen.
- **The bosses**, one every fifth level: rubber, scissors, sharpener, highlighter, stapler, glue and
  compasses, on two short legs, each with its own silhouette, face, colour and name. They climb to
  each rank's strongest and grow up to the ninth's size. The highlighter, the glue and the compasses
  throw balls of ink. Same rig and three clips for all; at most 2,600 triangles. When a boss falls it goes in a cloud
  of chalk and its own shavings.
- In code the bosses and leaders keep their first ids (`Skeleton_*.glb`, `crossbow`…): saves and level
  data hold them, `view/cast.gd` says who plays each.

## World

The deck is a ruler with its centimetres engraved, resting on big crayons across the page. The notebook
lies a drop below: squared, lined and dotted pages one after another, with crayons, pins, clips, paper balls and
rubbers about, and cut-out drawings that pop up on card stands beside the ruler. Behind, past the
spiral, a page stands up with a crayon drawing of hills, clouds and a sun, or stars and a moon at
night. Things repeat in 48 m tiles that follow the camera, each kind one MultiMesh.

The chase camera films a small squad from lower and nearer, so five soldiers fill the frame as
hundreds do, and glides back as the squad grows (full from 60 soldiers, further for a big crowd),
upright only: sideways the full rig already fills the short screen. In a boss fight it moves back and
tilts just enough to keep the whole boss under the HUD.

**Gates** are two blackboards in a wooden frame with the operation in chalk, and the equation under it
when there is one. Under each, a tinted panel and its half of the ruler: teal when the gate keeps or
grows the squad, purple when it shrinks it; in Captain and Legend every panel is the same gold, so the
colour gives nothing away. The gate the squad is heading through lights up and grows, the other dims,
and it bursts in chalk when crossed. Far boards are drawn up to 1.9 times bigger and lifted 1.6 m
upright, 1.6 times and 1 m sideways, clear of the HUD.

**Weapons** lie turning on a pad of sticky notes with their name: a stapler ×2, a ballpoint pen ×3. With
none the squad shoots small pencils, the stapler staples in pairs, the pen paper darts. Shots fly
below the numbers on the gates and beside a boss's face, never over it.

**A boss** shows from 150 m away, drawn bigger while far, and the camera pushes in on him for a moment. He strikes as he
reaches the squad and then every second: a lunge, a shockwave over the ruler, a shake, and what he
ate rises in red over the count, which moves out of his way. A ball of ink flies at where the squad stands,
over a red ring with a light fill; moving out dodges it, and the leader is seen inside it.

## Screens

Cards are squared sheets torn out of the notebook and taped down, buttons pieces of card coloured in with
crayon, icons stickers (`view/stationery.gd`, drawn by `tools/art/stationery.py`). Behind every
screen but the menu, a notebook page.

- **Menu**: the world itself, the title of cut-out letters, a crayon button per rank with its sticker and
  its operations in small type, and Endless. Top left, the daily level ("new today!" until it is won, then its
  stars and the days in a row) and Practice; top right, the bosses' page (a monster sticker), How to play,
  mute and Settings. The player's leader cheers bottom left; bottom right, the next boss of the chosen rank.
  On a short screen they shrink or move to the margins, never under a button.
- **Level map**: tiles of 3 columns upright and 5 sideways with their stars, the boss's portrait on every
  fifth level, padlocks, the next level pulsing; arrows, swipe and page dots.
- **Run**: one paper card at the top with the level, the counts, a pencil that fills as the level goes by and, on
  the same line, the weapon in hand; a boss adds his portrait, his name and a crayon for his health, and the weapon moves up. "Think!" counts down in the top-left corner beside a ring.
- **Result**: on a win the player's own pencil cheers on the card's edge (upright), with a school mark in
  red by the stars earned, the gate that cost the most, and confetti.
- **How to play** has a sticker beside each section; **About** one block per credit.
- **First play** of Recruit level 1: a hint under the HUD, a line of text over a fingertip sliding to the better gate,
  then to the first wave's lane.

## Expert

Ten levels for the very keen: every gate is a two-step sum, every gate pauses for 5 seconds, gates
are all gold, and taking the worse gate ends the level on the spot with "Wrong gate! +(2³+9)
left 26 soldiers and ×(√100÷2) left 45." Random choices never win one (balance report).

## Sound

Every effect is synthesised by `tools/generate_sounds.py` (nothing sampled): a pop on every button,
a rising arpeggio through a gate that adds (higher for a bigger gain) and a falling one through a
gate that takes, soft ticks while shooting, crunches on hits (never more than one every 60 ms), a
ticking countdown while thinking (sharper in the last three seconds), a low boom and a buzz when the
boss wakes, a fanfare or a fall at the end, a ding per star. Two chiptune loops, calm for the menus and
faster for the run. Sound, music and vibration each have a switch in Settings, saved, and the corner
speaker mutes both sound and music at once; music pauses with the app.

## Icon

The pencil leader cheering beside a big yellow plus, both cut out as stickers, on a blue squared page:
rendered from the game's own model and laid out by `tools/generate_store_assets.py`, which draws the
feature graphic and the store cards too. The monochrome layer is the figure with its ink cut out.
Checked at 48–144 px on light and dark wallpapers, round and squircle masks and monochrome
(`scripts/engine_icon_preview.py`) before every release.
