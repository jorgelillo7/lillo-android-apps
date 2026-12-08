# Minigolf: study and proposal

Status: **1.1 on Google Play**, 1.2 (twists and cosmetics) merged and not yet released from `engine/minigolf` (concept A, "¿Hoyo en uno?" / "Putt Dash"). What was built differs from this proposal where `engine/minigolf/README.md` and `docs/decisions.md` say (the ball is our own simulation; 18 holes, not 27). A new engine game (Godot, `engine/<game>/`) in the family's
terms: free, no ads, no purchases, no account, no server. Written 2026-12-02; store facts were read
from the Google Play listings that day (English listing, US store) unless a line says otherwise.

Costs use one unit throughout: a **session** is one focused working session that ends in a
reviewable PR (Summandos' art pass and League Cards' patches were each a handful of these). Size is
given as megabytes added to the arm64 APK.

The reference the owner liked (a minigolf mini-game inside *playus*) sets the level of polish and
the mood only. Nothing of its art, layout, branding or name is used.

## 1. Competition on Google Play

### The big multiplayer games

| Game (developer) | Installs | Rating | Ads / IAP | Core loop | Multiplayer | Monetisation |
|---|---|---|---|---|---|---|
| Golf Battle (Miniclip) | 100M+ | 4.7 (1.32M reviews) | ads + IAP | 3D minigolf holes, pull back and release; everyone plays the hole at once | Real time, up to 6, strangers or Facebook friends | Coin entry fee per match, clubs and balls to collect and upgrade, chests |
| Mini Golf King (RisingWings) | 10M+ | 4.3 (788K) | ads + IAP | 1v1 minigolf on a trophy ladder | Real time 1v1, Facebook friends | Coin bets, clubs, balls and gloves upgraded, tees sold in packs |
| Golf Rival (Zynga) | 10M+ | 4.4 (593K) | ads + IAP | Real golf holes (600+), 1v1 duels and tournaments | Real time 1v1 | Clubs and balls to collect, "club mods" to upgrade them (listing); reviews say paying is needed after stage 8 |
| Golf Clash (EA) | 10M+ | 4.3 (2.14M) | ads + IAP | Real golf, 9 or 18 holes, 1v1 and solo tournaments | Real time 1v1 | Virtual currency and random item packs (stated at the top of its listing), clubs and balls |
| Ultimate Golf! (HypGames) | 10M+ | 4.5 (152K) | ads + IAP | Real golf, duels and a 20-player "royale" | Real time | Consumable balls, clubs, pop-up offers |
| Mini Golf Club (BoomBit) | 1M+ | 4.6 (180K) | ads + IAP | 6-player minigolf matches, characters | Real time, 6 | Ads on most rewards, an "ad removal" purchase, clubs and balls |
| Golf Blitz (Noodlecake) | 1M+ | 4.3 (55K) | ads + IAP | 2D side-view **race**: four players on the same hole, first in wins | Real time, 4; friend matches, teams | 18 balls each with an upgradeable level, golfer skills levelled with XP, cards traded in teams (listing) |
| Extreme Golf (HAEGIN) | 1M+ | 4.5 (40K) | ads + IAP | Real golf, 8 players at once, no waiting | Real time, 8 | Clubs and balls |
| Golf Strike (Miniclip) | 1M+ | 4.5 | ads + IAP | Golf Battle's formula on real-golf holes | Real time, 6 | Same as Golf Battle |
| Golf Guys (Voodoo) | 1M+ | 4.4 (14K) | ads + IAP | Hyper-casual "battle royale" golf: race, minigolf, target | Presented as real time | Ads and IAP (details not checked) |

### Solo, hyper-casual and small games

| Game (developer) | Installs | Rating | Ads / IAP | What it is |
|---|---|---|---|---|
| Mini Golf 3D Classic (J. M. Gaines) | 1M+ | 3.8 | ads | Six 18-hole courses, leaderboards; ads removed only with coins earned by watching ads |
| Mini Golf 2D: Arcade Golf (Zypong) | 500K+ | 3.8 | ads | Top-down holes, endless mode |
| Coffee Golf (Shallot Games) | 500K+ | 4.0 | ads + IAP | **A daily course**: five holes in any order, share the score |
| Mini Golf Game - Putt Putt 3D (ViralMedia) | 100K+ | 4.0 | ads + IAP | Hyper-casual 3D holes |
| Golf Peaks (Afterburn) | 100K+ | 4.3 | none (paid, $2.99) | Card-driven golf puzzle, 120 levels |
| OK Golf (Playdigious) | 100K+ | 3.3 | none (paid, $1.99) | Calm golf on small dioramas |
| Desert Golfing (Captain Games) | 100K+ | 3.9 | none (paid, $1.99) | Endless minimalist 2D golf |
| Mini Golf 1000 (Wasabi) | 50K+ | 4.3 | ads + IAP | 1,000 stroke-limited holes, three daily holes after |
| Golfle: Daily Cave Golf (Giant Margarita) | 1K+ | 4.4 | free; IAP, no ads | **Nine daily holes, share the scorecard**, full game unlock |
| Daily Golf (Smooth HQ) | 1K+ | 3.6 | ads | **One hole a day, one attempt, the same for the world**, share the result |
| Mini Golf Journey (Narcade) | 1K+ | 4.8 | ads + IAP | Top-down, 2,000 holes, 35 obstacles, daily three holes, boosters |
| Solo Mini Golf (clear choice mobile) | 1K+ | 4.4 | paid ($0.49) + IAP, no ads | Solo courses |
| Mini Golf Worlds: Multiplayer (Rocket Jump) | 1K+ | 3.2 | ads + IAP | 100+ 3D holes, turn-based online |
| **Parzle: Mini Golf Puzzle** (Farcrak Labs) | 100+ | 4.5 | **none, free** | Calm physics puzzles, 108 campaign holes, endless, **daily hole with a result to share, pass and play for 2 to 4** |
| Walkabout Mini Golf (Mighty Coconut) | 100+ | 3.0 | paid + IAP | The phone edition of the VR game |

Not on Google Play: **WHAT THE GOLF?** (Triband's support page says it is not available on Android;
it is on Apple Arcade, Switch and PC). **Golf With Your Friends** and **Golf It!** showed no phone
version in one search (PC and consoles; not checked further). The reference, **playus** (Dapps,
1M+, 4.8, ads + IAP), is not a golf game: a different one-minute mini-game every day, a group
leaderboard and seasons; minigolf is one of its rotating games.

### What players say

Patterns from the reviews each listing shows first, read on 2026-12-02 (a few reviews per game, so
a pattern, not a count):

- **The economy, more than the ads, is what hurts the big ones.** Golf Battle: a coin fee to
  enter, a payout that loses coins on average, gear that decides matches, "adjusted to drive
  microtransactions". Mini Golf King: coins lost to opponents far above one's trophies, no way to
  try a club without betting. Golf Rival, Golf Clash, Ultimate Golf: "after stage 8 you need to
  pay", constant upgrade offers, consumable balls that cost more than a win returns.
- **Players suspect the physics is tuned against them.** The same complaint in Golf Battle (ball
  curves or stops at random), Golf Clash ("perfect" shots that slice), Ultimate Golf ("the physics
  change"), Golf Blitz ("aim is off after a few wins"), Extreme Golf (inconsistent wind). True or
  not, an economy on top of physics destroys trust in the physics.
- **Matchmaking and bots**: matched against players far above, or suspecting the rivals are not
  people.
- **Real physics bugs in the small 3D games**: invisible bumps that send the ball back, a ball that
  stops on a steep slope or never stops on a turntable, jumps that cannot be made (Mini Golf Club,
  Putt Putt 3D, Mini Golf 3D Classic).
- **Ads where they are heavy**: an ad after the first hole, ads mid-game, "ad removal" that still
  leaves ads on every reward (Mini Golf Club, Mini Golf 3D Classic, Putt Putt 3D, Coffee Golf).
  Golf Battle itself is not ad-heavy; its problem is the coins.
- **What they praise**: quick holes, simple pull-back controls, clever courses, playing with
  friends, everyone on the hole at once with no waiting (Golf Battle, Golf Blitz, Extreme Golf),
  and of playus: short games that are "ideal to compete between friends, family or colleagues".
- **Running out of holes**: content that ends (Golf Guys "very repetitive", Mini Golf 1000's
  impossible leftovers).

### The gap, honestly

- **"Minigolf without ads" is not the gap.** Parzle is free (price 0 on its listing) with no ads and no purchases and
  already has calm physics puzzles, a daily hole with a shareable result and pass and play. Golfle,
  Coffee Golf and Daily Golf own "a daily course, share your score". Golf Peaks, OK Golf and Desert
  Golfing are clean paid games. A calm solo minigolf or a daily hole from us would be "one more,
  done well".
- **Playing against your own friends is only offered by the games with an economy**, in real time
  (everyone online at once), through Facebook or an account, and with gear that changes the shot.
- **Nobody offers what the reference does, as a game of its own**: the same hole for a private
  group, each one playing when they can, a clock instead of a stroke count, and the group's times
  side by side. playus has it one day in many, inside an app with ads, purchases and limited tries.
  I found no 3D minigolf on Play where a friend's run comes back as a ghost on your hole
  (searches: "mini golf", "minigolf", "mini golf with friends", "minigolf race friends",
  "async golf friends daily hole", English and Spanish).
- So the room is narrow and clear: **a timed minigolf race for a group, by link, with friends'
  ghosts, in 3D at the reference's polish, with nothing to sell and the same ball for everybody.**
  The promise "the same physics for all, no gear" answers the genre's most repeated complaint.

## 2. Differential value

Five candidates, scored 1 to 5 (5 is best; for cost, 5 is cheapest). "Fit" is what we already
have: Godot and `lillo_core`, links on `jorgelillo7.github.io` with the data in the fragment, a
daily seed (Summandos), a weekly code pasted into the group (El Gran Llorón's jornada), no server.

| # | Concept | Why people would choose it and stay | Appeal | Distinct | Fit | Cost | Total |
|---|---|---|---|---|---|---|---|
| A | **The group's race**: a short round of holes, the same for everybody that day; your time and your ghost travel in a link; friends' ghosts and times appear on your hole and on the day's table | The reference's hook as a whole game. A reason to open it every day that comes from the group's chat, not from a notification. Same ball for all: skill only | 5 | 4 | 5 | 3 | **17** |
| B | **Daily hole, strokes**: one hole a day, a scorecard to share (the Wordle of minigolf) | A two-minute habit | 3 | 1 | 5 | 5 | 14 |
| C | **Calm puzzle campaign**: 100+ holes, each a small physics puzzle, no clock | A game to finish; good for people who dislike pressure | 3 | 1 | 4 | 2 | 10 |
| D | **Pass and play**: 2 to 4 on one phone or tablet, a 9-hole round, a paper-style scorecard | Families and a table of friends; no network, works on a plane. The big games do not have it | 4 | 3 | 5 | 4 | 16 |
| E | **Hole editor by link**: build a hole from the pieces, send it; the group races on it | The group makes its own content, so it never runs out | 4 | 4 | 5 | 2 | 15 |

Why the scores:

- B and C are what Parzle, Golfle, Coffee Golf, Daily Golf, Golf Peaks and Mini Golf Journey
  already are; C also costs the most, since its value is the number of handmade holes.
- A is the only one that is both wanted (the owner's own reference, playus' best-liked trait, the
  praise for "everyone on the hole at once") and unoccupied as a dedicated game. Its cost is the
  link, the ghost and the table, most of which League Cards' jornada has already proved.
- D costs little once the holes exist and widens the audience beyond one group of friends.
- E depends on the data-driven hole format that A needs anyway, so it is a natural second release,
  not a first one: an in-game editor is a screen-heavy feature.

**Recommendation: A, with D inside it as a mode and B absorbed as its daily round; E is the first
big update.** A solo player still gets a full game (courses with medals), so the game does not
depend on having a group, but the group is why it is different.

### Name (the owner decides)

| | Recommended | Alternatives |
|---|---|---|
| Spanish (the question) | **¿Hoyo en uno?** (chosen) | ¿Quién llega al hoyo? |
| English | **Putt Dash** | Putt Sprint · Putt Rally |

- A question in the family's pattern ("¿Quién miente?", "¿Quién llora esta jornada?") in words
  every Spanish speaker uses for the best putt there is.
- Checked on Play on 2026-12-02: "¿Hoyo en uno?" is free as a title, though its search is owned by
  Golf Battle and Uno; no app is titled "Putt Dash" (Spanish and US stores).
- Keep "Putt-Putt" (with the hyphen, a registered brand of courses and of old children's games)
  out of the title and the listing; "putt" alone is the common word.
- Package `com.jorgelillo.minigolf` and folder `engine/minigolf`: English, generic, never changes
  whatever the title ends up being.

## 3. Design of the recommended game

### The idea in two lines

A round is three short holes on floating islands; the clock runs from the first putt until the third ball
drops. Everybody gets the same round each day, and a link carries your time and your ghost to the
group, where each friend races it on their own phone.

### Controls

- **Pull back anywhere** on the screen (a slingshot): the direction is opposite to the drag, the
  power is its length, shown by an aim line from the ball whose dots grow with power, and by three
  haptic ticks at one third, two thirds and full.
- **Release to shoot; drag back to the start to cancel.** A cancel ring appears under the finger's
  starting point so the gesture is discoverable.
- **Aim help** (a setting, on by default in the first course): the line shows the first bounce.
- **Shoot again as soon as the ball is slow**, not fully stopped (below about 0.3 m/s): in a race,
  waiting for the last centimetre of roll feels like lag. The ball shows a ring when it is ready.
- **Camera**: automatic. It frames tee and cup when the hole is short, follows the ball with a
  soft lead otherwise, and never rotates by itself during a drag. A "look" button, held, shows the
  whole hole. No pinch or free camera in v1: one finger plays the whole game.
- **Power curve**: fine at the low end (the first half of the drag gives a third of the power),
  since "one tap is as strong as a driver" is a complaint in this genre.

### Physics feel

- A heavy, honest ball: it rolls, loses speed steadily like on felt, banks off rails at the angle
  one expects and comes back down a slope it cannot climb.
- **The cup forgives**: a ball passing the cup below a capture speed drops in; faster, it lips out
  with a small deflection. The capture is a rule, not a pit in the floor, so it is identical every
  time and can be tuned.
- **Off the island**: the ball returns to where it last rested, with 2 seconds added. No strokes
  limit: a bad hole costs time, never a "game over".
- **Surfaces and toys**, introduced one per few holes: sand (slow), ice (long), boost strips,
  bumpers, ramps and jumps, bridges, tunnels, moving gates, fans, a windmill's blades. Everything
  that moves is driven by the round's clock, so it is in the same place at second 7 for everybody.
- One ball for everybody. No clubs, no upgrades, no power-ups: said on the store page.

### Holes and courses

- A hole is 10 to 25 seconds for a good player; a round of three is about a minute.
- **First release: 3 courses of 9 holes (27 holes).** Each course is an island theme with one new
  idea every three holes: Meadow (rails, banks, ramps, bumpers), Coast (sand, water, bridges,
  boost strips), Sierra (ice, jumps, fans, moving gates).
- Every hole stores its three medal times and a reference run (the shots that earn gold), which a
  test replays: no hole ships that cannot be finished.
- Holes are data (section 5), so later courses and the editor add content without code.

### Modes

| Mode | What it is |
|---|---|
| **Today's round** | Three holes picked by the date, the same for everybody, with a daily twist some days (mirrored, icy, small cup, night). The first finished run is the official time; after it the round is practice, as the jornada does |
| **Courses** | The 27 holes one by one or as a 9-hole course against the clock; bronze, silver, gold; a course's gold cup |
| **Local play** (was Pass and play) | 2 to 4 players on one device, a round or a course; each plays the hole in turn, against the clock or, with the clock off, counting strokes; the scorecard between holes, every winner named on a tie; names, avatars and the clock switch remembered |
| **Normal** | The 18 holes in a row with no clock, each against its par (it replaced Stroll, any hole with no clock, when the first players asked for a round of golf). For children, for calm, and the accessibility answer to time pressure |
| **Hole in one** | One putt a hole up a ladder of the holes with a forgiving one-shot window; a miss ends the run. What the game's Spanish name promises |

### Progression

- Medals per hole, a cup per course, courses unlocked by medals (bronze is enough; nothing is
  locked behind gold).
- Cosmetics only, earned by playing: ball colours and patterns, trails, the flag. They are visible
  on your ghost, so the group sees them. Nothing changes the shot.
- Personal records per hole and per daily round, a streak of days played (shown, never nagged: no
  notifications in v1).

### The race without a server

- **Share**: the end of a round offers "send to the group": a short text (name, time, medals as
  emoji) and a link `https://jorgelillo7.github.io/g/#<code>`. The code holds the day, the name
  and avatar, ball cosmetics, the time and strokes per hole and a compressed path of the ball
  (the ghost).
- **Receive**: tapping the link opens a small page with the result and an "open in the game"
  button (and the Play link for whoever does not have it); the game also reads a link or code from
  the clipboard, as El Gran Llorón does. A received run of today joins the day's table and its
  ghost appears on the holes: a translucent ball with the friend's avatar above it.
- **Ghosts play their recorded path**; nothing is re-simulated on the receiving phone, so the race
  does not depend on two phones computing the same physics.
- **The table**: today's times for everyone whose link you opened, yours included, with medals;
  yesterday's stays visible. A group "season" (a weekly sum) can come later; the table is the loop.
- **Honour system**: a link is data anyone could edit; among friends that is fine and it is said
  nowhere as a "ranking of the world". The game validates what a link holds (sizes, ranges, the
  day) before storing it and never lets it overwrite the player's own results.
- **Challenge any hole**: outside the daily round, any course hole can be sent the same way ("beat
  my 11.4 s on Coast 5"), the hook `docs/plans/game-ideas.md` already names for every game.

### Onboarding

- The first launch is the first hole: a hand shows the pull-back once, the first hole cannot be
  failed (a straight line to the cup), the second teaches a bank shot, the third the clock.
- No menus before playing; name and avatar are asked the first time something is shared.
- "How to play" is one `LilloInfoCard` with four illustrated lines.

### Sound

Every sound from `lillo_sfx.py`, played through `LilloAudio`: a putt whose pitch follows the
power, rail knocks scaled by speed and throttled, a rolling loop, the cup's rattle and drop, a
splash, bumper, boost, the "3, 2, 1, go" and a medal jingle. Music: one calm loop per course, CC0
or synthesised, with its own switch. Haptics on shot, rail, cup.

### Accessibility

- Normal removes time pressure; aim help can stay on for ever.
- Colours carry no rule alone: ready ring, surfaces and ghosts differ by shape or pattern too, and
  the palette passes `LilloColours`' colour-vision test like Summandos' squad colours.
- A "calm camera" switch (no shake, no zoom punches) that follows the system's "remove animations".
- Text at the sizes Summandos settled on after its art pass; the timer is the biggest thing on
  screen and never sits over the ball.
- One finger, either hand, anywhere on the screen.

### Tablets and landscape

Sensor orientation as in every engine game. Upright, the camera looks along the hole from behind
the tee; sideways, it frames the hole across and the timer, table and buttons move to the sides.
Tablets get a wider frame and a two-column table. Pass and play is at its best on a tablet on the
table: the layout is checked there first.

## 4. Art direction

### The look: a toy world of our own

The mood to reach is the reference's: low-poly, pastel, sunny, floating islands, chunky readable
shapes. The identity must be ours, so every signature of the reference is replaced, not recoloured:

| The reference has | Ours |
|---|---|
| Hexagonal grass islands | **Rounded islets like pebbles**, cut in layers: grass on top, a cream chalk band, a coral underside tapering to a point, small waterfalls off an edge |
| Chunky cube trees, faceted grey rocks | Round and cone trees with faceted crowns in two greens and a blossom pink; warm sandstone rocks |
| Thick terracotta-orange rails | **White-painted rounded rails with one coloured stripe per course** (teal Meadow, coral Coast, violet Sierra): the rail is how a course is recognised in a screenshot |
| Cream arch bridges, towers with brown roofs | **Landmarks from a Spanish summer**: a whitewashed windmill, a striped lighthouse, a tiled fountain, a beach bar, a bandstand, a stone aqueduct as the bridge, a cable-car cabin in the Sierra |
| Pink round bumper | Bumpers as fairground drums and buoys, each course its own |
| Big white timer, four round avatars with times | Our outlined type (`LilloTheme`), the timer on a small flag-shaped plate; friends as illustrated avatars on a side strip, and **on the hole itself as ghosts** |
| Empty pastel sky | A sea of clouds below, drifting, with distant islets and a hot-air balloon; `LilloBackdrop` for the sky bands |

The Spanish-summer landmarks give it the family's voice (the same world as the grandma and her
slipper) and are something no minigolf on Play has. No real brand, building or sign is copied.

### Palette

A light look and a dusk look, as every app has two. Starting values, to be tuned on screen and
checked with `LilloColours`:

| Role | Day | Dusk |
|---|---|---|
| Sky top / bottom | `#8FD3F4` / `#FDE9C9` | `#3B2F63` / `#F7A27A` |
| Fairway | `#7ED67A` | `#4FA98A` |
| Fairway stripe (mown bands) | `#6CC96A` | `#449A7E` |
| Rough / island grass | `#58B368` | `#3C8C73` |
| Island chalk band | `#F6E7C8` | `#D9B9A6` |
| Island underside | `#E88F7A` | `#A0527A` |
| Rail body | `#FFF8EC` | `#F3E3D3` |
| Course stripe: Meadow / Coast / Sierra | `#22B8A7` / `#FF6F59` / `#8B6FE8` | same, lit |
| Sand / water / ice | `#F3D38A` / `#4FC3E8` / `#CFEFFF` | toned |
| Ball | `#FFFFFF` with a dark outline | glows slightly |
| Ink (text, outlines) | `#2B2540` | `#1C1830` |

The fairway is the brightest large surface and the ball the brightest small one, so the eye finds
the ball first; rails are near-white so the coloured stripe and the ball's shadow read against
them.

### Where each piece comes from

| Need | Source | Notes |
|---|---|---|
| Track pieces for the first playable build | **Kenney Minigolf Kit** (CC0, 125 assets: "tiles, balls, flags and clubs" per its page; which obstacle pieces it has is checked when it is fetched) | A small free CC0 kit may be committed whole with its credit, as Kenney's blasters are in Summandos. It makes milestone 1 about feel, not modelling |
| The final modular track set | **Blender by script** (the `designer` role) | One script that builds every piece from the same parameters (tile size, rail profile, bevel, stripe): straight, corner, wide corner, T, cross, end with cup, tee, ramp up/down, hill, dip, bank, jump lip, narrow, split, bridge deck, tunnel, sand/ice/boost inlays. Vertex colours, no textures. A script guarantees every piece meets its neighbour exactly, which is also what the physics needs (section 5) |
| Islets, cliffs, waterfalls | Blender by script | A noise-shaped rounded mass per hole footprint, generated from the hole's data so every hole gets its island without hand work |
| Trees, rocks, flowers, fences, clouds | CC0 nature sets: Kenney's Nature Kit (CC0, 330 assets: trees, rocks, foliage), Quaternius' stylised nature packs (**licence and contents not verified in this study**), or scripted | Instanced with `MultiMesh`; repainted with the palette |
| Landmarks (windmill, lighthouse, fountain, bandstand, aqueduct, cable car) | Blender by script: done in 1.2 (`engine/minigolf/tools/blender/landmarks.py`) | The moving ones (sails, the lamp) are separate parts driven by the clock; colours are palette roles resolved per look and course |
| KayKit | Its free Mini-Game Variety Pack is CC0 but shows no minigolf pieces on its page: **not needed**; its characters stay with Summandos | No bought pack is planned, so nothing has to stay out of the repo and CI can build the real game |
| Avatars (16 to start), key art, the icon's subject, How-to-play icons, the feature graphic | Gemini 2D through `scripts/art_lib.py`, the glossy cartoon house style | Avatars are caricature types (the grandma, the lifeguard, the waiter, the cyclist), never real people |
| Ball patterns, trails, confetti, splash, dust, sparkles | Shaders and `LilloFx`; a few small textures | |

### How it beats the reference

- **Depth and light**: one shadowed sun with soft contact shadows under ball and props, a rim of
  light on the islet's edge, clouds moving below. The reference is flatly lit.
- **Motion everywhere, cheaply**: trees and flags sway in the vertex shader, waterfalls scroll,
  the lighthouse lamp turns, a balloon drifts. Honouring "remove animations".
- **A ball that feels alive**: a trail that grows with speed, dust on rail hits, a squash on
  bounces, the cup's rattle, flag and confetti on a medal, a slow-motion beat only on a hole in one.
- **Friends on the course**: ghosts with avatars racing beside you instead of four faces in a
  corner.
- **Two looks** (day and dusk with lit lanterns) and a different silhouette per course.
- **Outlines from the core** (`outline.gdshader`) on ball, flag and landmarks, so the store
  screenshots read at thumbnail size.

Original pieces only: no shape, layout or colour scheme lifted from playus or from any minigolf
game. The first art review compares our screenshots with the reference side by side for exactly
that.

## 5. Tech plan

### Physics

- **The engine's 3D physics comes back into the profile.** Summandos and League Cards build
  without it (`disable_physics_3d = "yes"`, `module_jolt_physics_enabled = "no"`,
  `module_godot_physics_3d_enabled = "no"`); this game sets `disable_physics_3d = "no"` and enables
  one of the two engines. `scripts/engine_profile_check.py` already knows physics bodies.
- **Which engine is a measurement, not an opinion**: milestone 0 runs the same test hole on Jolt
  and on Godot Physics (Godot 4.7.2, pinned) and compares seams, slopes, rest behaviour, repeat
  runs and the size each adds to Summandos' 21.2 MB slim APK.
- **The ball**: a `RigidBody3D` sphere, continuous collision detection on, physics at a fixed
  60 ticks per second with physics interpolation for drawing (120 if the spike shows tunnelling at
  full power). Rolling resistance, the "slow enough to shoot" rule and the stop threshold are our
  own code in `_integrate_forces` (the engine has no rolling friction), per surface from one table.
- **The known trap is the seam between pieces**: a sphere rolling over two colliders that meet
  catches the internal edge and hops, which is the "invisible wall" players report in other 3D
  minigolf games. The plan avoids it by construction instead of trusting a setting:
  - colliders are **built from the hole's data, not from the meshes**: the course builder merges
    all coplanar floor cells into the largest boxes, and rails into long boxes and convex arcs;
  - ramps and hills are convex shapes whose edges overlap the neighbouring floor slightly below
    its surface;
  - a test rolls a ball across every pair of pieces that can touch and fails on any vertical
    speed above a threshold.
  Jolt's edge settings (active edge threshold, enhanced internal edge removal) are tried in the
  spike as a second defence; the docs do not promise they solve it.
- **The cup is a rule**: an `Area3D` plus speed check, then a scripted drop. No hole in the floor
  collider, so no edge to catch.
- **Moving obstacles** are `AnimatableBody3D`s whose position is a pure function of the tick
  count since the hole began.
- **Fallback** if neither engine gives clean rolling: our own fixed-step ball simulation in
  `game/` (a sphere against the same merged boxes and arcs, a height function per piece). It is
  more code but pure, fully testable and lets the physics module go again. The level format
  below is the same for both, which is why the spike can decide late.

### Determinism: what is needed and what is not

- The Godot Jolt project says it cannot guarantee deterministic simulations, users report the
  same of Godot Physics, and different CPUs can differ in the last bit. So **the race never
  depends on two phones agreeing**:
  a ghost is a recorded path, a result is a recorded time.
- **Time is counted in physics ticks**, not wall-clock: a phone that drops frames is not
  penalised, and a time is an integer that compares exactly.
- What the tests need is weaker and reachable: **the same build on the same machine repeats a
  shot exactly** (fixed tick, no randomness in the simulation, obstacles from the tick count).
  The spike verifies that before anything is built on it.

### Where the rules live

`game/` never touches a node, `view/` never decides an outcome; physics bodies are nodes, so the
simulation gets its own folder:

```
engine/minigolf/
  game/     hole data and validation, shot model (drag -> impulse), surfaces table, scoring and
            medals, today's round from the date, progress, share code, ghost encoding, palette, texts
  sim/      builds colliders and the ball from a hole's data and steps them; reports events
            (ready, rail hit, off the island, holed at tick N). No meshes, no camera, no sound
  view/     meshes for the same data, camera, ghosts, effects, screens
  main.gd   wires the three
```

`sim/` runs headless, so GUT drives real shots without drawing anything.

### Level format

A hole is a small data resource, read by `sim/` (colliders), `view/` (meshes) and the tests:

```
id, course, name
cells:    [piece, x, z, level, quarter-turns, surface]   square grid, 2 m cells, levels of 0.5 m
tee, cup: cell + offset
movers:   [kind, cell, period in ticks, phase]
props:    [kind, position]                              decoration, no collision
medals:   [gold, silver, bronze] in ticks
solution: [[tick, angle, power], ...]                   the reference run a test replays
```

- About 60 to 150 bytes a hole once packed: a custom hole fits in a link, which is what makes the
  editor (concept E) cheap later.
- `tools/solve.gd` finds each hole's reference run and its medal times (the planned
  `tools/hole_board.py` and `tools/medals.gd` were never written).
- Today's round is `hash("minigolf-daily-%d" % day)` over the hole list, the way
  Summandos' daily level is drawn from the date; its twist comes from a shuffle of each block of
  eight days, `hash("minigolf-twists-%d-%d" % [block, try])`: four plain days and each twist once, the first try that never repeats a twist on consecutive days nor gives more than two twist days in a row, and the first block opens on mirrored or night (1.2).

### The link

- Code = a version byte, the day, name (12 characters at most), avatar and cosmetics ids, then per
  hole: ticks, strokes and the ghost. The ghost is the ball's position ten times a second,
  quantised to 5 cm, delta-encoded and deflated (`PackedByteArray.compress`), in URL-safe base64.
- Budget: three holes of 25 s are 750 samples; expected 1 to 2 KB of code. **To measure in
  milestone 3**; the repo's limits for links are 32,000 characters and 256 KB inflated, far above
  it. If chats mangle links that long, the fallback is a result-only code of about 40 characters
  (table without ghosts).
- A link is untrusted input (`docs/decisions.md`): the decoder checks the version, the day, the
  size before and after inflating, every range, and that a path stays inside the hole's bounds;
  tests feed it truncated, oversized and hostile codes.
- Opening it: the web page `/g/` on `jorgelillo7.github.io` (new; the repo has `/c/`, `/j/`, `/p/`, `/t/` and `/stadium/` today, so `/g/` is free; the game's privacy
  page goes there too) with a button for the game's own scheme, plus the clipboard path. The
  scheme needs an Android manifest entry, which League Cards 2.x added with its export plugin
  `addons/league_android` (removed in 3.0, in history up to `league-cards/v18`); that forces Godot's Gradle build, and League Cards' phone APK is about
  55 MB that way against about 25 MB without. **Decided in 1.1:** kept. The phone APK grows
  (the engine is stored uncompressed, 49 MB) but the Play bundle does not (18.9 MB for 1.1
  against 28.1 MB for 1.0.2's), so the Play download is not hurt. The plugin is
  `engine/minigolf/addons/minigolf_android`; the Android calls are the core's `LilloAndroid`. The
  shared `/g/` link is a verified App Link: the Play signing key's SHA-256, printed by the Play
  status workflow, is in the site's `assetlinks.json`.

### Reuse from `lillo_core`

| Already there, used as is | For |
|---|---|
| `LilloTheme`, `LilloIconButton`, `LilloSafeArea`, `LilloFx`, `LilloStars` | Every screen, toasts, pop-ins, confetti, medals |
| `LilloLevelMap` | The courses' hole map with medals and padlocks |
| `LilloAbout`, `LilloInfoCard`, `LilloSwatchPicker` | About with credits (Kenney), How to play, ball colours |
| `LilloAudio`, `lillo_sfx.py` | Sounds, music, haptics, their switches |
| `LilloSettings` | Preferences and progress |
| `LilloBackdrop`, `LilloMaterials`, `outline.gdshader`, `LilloColours` | Sky, flat and banded materials, outlines, palette tests |
| `LilloCapture`, `engine-shot.sh`, `engine-test.sh`, `engine-export.sh`, `engine-release.sh`, `store_assets.py` | Screenshots, tests, export, release, listing graphics |

New shared code (it is the second game to need each, so it moves to the core in the same change
and the first game switches over, per the reuse rule):

| New in `lillo_core` | Comes from | Used by |
|---|---|---|
| `share/` `LilloShareCode`: versioned pack and unpack, URL-safe base64, size limits, finding codes in pasted text | League Cards' `chronicle.gd` (`find_codes`, the link constant) | League Cards, minigolf |
| `share/` the Android export plugin for a game's link scheme, parametrised | League Cards' `addons/league_android` | League Cards, minigolf (if milestone 3 keeps it) |
| `save/` `LilloDaily`: day and week numbers, a seed from a name and a day | Summandos' `level.gd` daily, League Cards' `jornada_week` | All three |
| `ui/` `LilloAvatarPicker` and a results table row | new | minigolf first; League Cards' table could adopt it |
| `ui/` `LilloDragAim` (pull-back gesture with cancel zone and haptic steps) | new, kept in the game until a second game wants it | minigolf |

### Size and performance

- **Size budget: 26 MB** for the slim arm64 APK without the link plugin: Summandos' 21.2 MB,
  plus the physics module (measured in milestone 0), plus under 3 MB of models, 2D art and sound.
  Vertex-coloured pieces of a few hundred triangles each keep the models small.
- **Performance target: 60 fps on a mid phone**, checked on the owner's phone and handheld.
  One dynamic body and under 200 static colliders is light; the cost is drawing. One mesh per
  hole and material (the builder merges pieces), props in `MultiMesh`, one shadowed light with a
  short shadow distance, the mobile renderer, no transparent overdraw beyond clouds and ghosts.
  A `--mode=stress` hole (the biggest hole, eight ghosts, every effect) reports frame time like
  Summandos' stress run and is compared on every art change.

### Test plan (GUT)

| Test | Proves |
|---|---|
| `game/`: hole validation (tee and cup on the track, every cell connected, movers in range) | No broken hole data |
| `game/`: shot model (drag to impulse, power curve, cancel zone) | Controls as specified, without a screen |
| `game/`: medals, scoring, today's round from a date (pinned for known days) | Everybody gets the same round |
| `game/`: share code round trip; truncated, oversized, wrong-day and out-of-range codes refused; a received code never replaces own results | The link's safety rules |
| `game/`: ghost encode and decode within 5 cm; size under the budget for the longest hole | The ghost fits a link |
| `sim/`: a shot repeated on the same build gives the identical rest position and tick | Same-machine determinism |
| `sim/`: every hole's solution holes out, within its gold time | Every hole can be finished; medals are reachable |
| `sim/`: a ball rolled across every pair of adjoining pieces never gains vertical speed | No seams |
| `sim/`: on each slope piece, a slow ball rolls back and a ball at rest on flat stays | No stuck or drifting balls |
| `sim/`: cup capture below the speed, lip-out above; off the island returns to the last rest with the penalty | The rules of the hole |
| `sim/`: movers at tick N are where the data says | Obstacles identical for everybody |
| Palette ΔE under simulated colour blindness | Surfaces, ghosts and the ready ring stay apart |

The solution test runs on CI (Linux, x86) and on the Mac (ARM): if the two disagree on a hole,
that hole's solution is too fine and is made more forgiving, which is also better design. Each
scenario in `openspec/specs/minigolf/` names its test; the smoke test plays the first hole of the
exported APK on the emulator by screen position.

## 6. Milestones to a first Play release

| # | Milestone | What exists at the end | Cost |
|---|---|---|---|
| 0 | **Spike and decisions** | One test hole from Kenney pieces on both physics engines; seams, slopes, repeat runs and size measured; headless `sim/` tests shown to run faster than real time (27 solutions must not cost minutes on every CI run); an APK on the owner's phone to judge the feel of the pull-back; physics engine, name and package decided; a line in `docs/decisions.md`; the change agreed in `openspec/changes/minigolf/` | 2 sessions; no size yet |
| 1 | **A hole that feels right** | The project (`engine/minigolf`, layout from `engine/README.md`), hole format, collider builder, ball, controls, camera, cup, falling off, clock in ticks; 6 holes with Kenney pieces; `game/` and `sim/` tests; upright and sideways | 4 sessions; size as measured in milestone 0 (my estimate: 22 to 23 MB) |
| 2 | **A game around it** | 27 holes in 3 courses with solutions and medals, hole map, Stroll and pass and play, onboarding, How to play, settings, About, sounds and music, progress, English and Spanish | 4 sessions (holes are most of it); +1 MB |
| 3 | **The race** | Today's round, share code and ghost, the day's table, ghosts on the hole, the `/g/` page, clipboard and (if kept) tap-to-open; `LilloDaily` in the core with League Cards and Summandos switched over, with a test pinning that Summandos' daily level for known days is unchanged (players on different versions must get the same level); hostile-link tests (the share code stayed `MinigolfShareCode` in the game until a second game needs it; `PENDING.md`) | 3 sessions; under +0.2 MB (the link plugin changes the build, measured here) |
| 4 | **Art pass** | Scripted track set, islets, three course looks, landmarks, avatars, key art, icon, effects, dusk look; stress run compared; side-by-side review against the reference for originality | 5 sessions (designer); +2 to 3 MB |
| 5 | **Release** | Engine profile and slim template, smoke test, store screenshots (phone and tablet, two languages), listing texts and feature graphic, release notes, privacy page and app card on `jorgelillo7.github.io`, README / OPERATIONS / DESIGN, the game in the Release workflow's choices and in PENDING; upload key (`scripts/new-upload-key.sh`, run by the owner); by hand in Play Console: create the app, content declarations (no ads, no data collected), first bundle; internal track for the group, then promotion with the owner's approval | 3 sessions, plus the owner's Play Console time, Google's review and, if the account is subject to it, the closed test before production (12 testers, 14 days: calendar time) |

**Total: about 21 sessions** to production, with a playable APK on the owner's phone at the end of
milestones 0, 1, 2, 3 and 4. The group can race from milestone 3 on the internal track, before the
art pass, which is when to learn whether the loop holds.

After 1.0, in order of value: the hole editor by link (concept E, about 4 sessions), a fourth
course, weekly group seasons, reminders for the daily round if the group asks.

### Risks

| Risk | Answer |
|---|---|
| Rolling over seams or slopes feels wrong | Milestone 0 exists for this; colliders from data; the own-simulation fallback |
| The ghost makes links too long for chats | Measured in milestone 3; result-only code as fallback |
| A solo player finds little to do | 27 holes with medals and the daily round work alone; pass and play needs no group |
| Level design takes longer than code | Holes are data with a board and a solution test; the editor later lets the group help |
| Looks too close to the reference | The replacement table in section 4 and the side-by-side review before the store shots |
| The link plugin doubles the phone APK | Kept in 1.1: only the sideloaded APK grows; the Play bundle stayed under 1.0.2's |

## Sources

Google Play listings (read 2026-12-02, `hl=en&gl=US`; names checked also with `hl=es&gl=ES`):

- Golf Battle: https://play.google.com/store/apps/details?id=games.onebutton.golfbattle
- Mini Golf King: https://play.google.com/store/apps/details?id=com.pnixgames.minigolfking
- Golf Rival: https://play.google.com/store/apps/details?id=com.sports.real.golf.rival.online
- Golf Clash: https://play.google.com/store/apps/details?id=com.playdemic.golf.android
- Ultimate Golf!: https://play.google.com/store/apps/details?id=com.hypgames.ultimategolf
- Mini Golf Club: https://play.google.com/store/apps/details?id=mini.golf.sports.club.games
- Golf Blitz: https://play.google.com/store/apps/details?id=com.noodlecake.ssg4
- Extreme Golf: https://play.google.com/store/apps/details?id=com.haegin.extremegolf
- Golf Strike: https://play.google.com/store/apps/details?id=games.onebutton.golfstrike
- Golf Guys: https://play.google.com/store/apps/details?id=com.Partyup.GolfRoyale
- Mini Golf 3D Classic: https://play.google.com/store/apps/details?id=com.fiveamstudios.minigolfclassic
- Mini Golf 2D: https://play.google.com/store/apps/details?id=com.zypong.dorfgolfing
- Coffee Golf: https://play.google.com/store/apps/details?id=com.shallotgames.coffeegolf
- Mini Golf Game - Putt Putt 3D: https://play.google.com/store/apps/details?id=ch.mcpipegames.golfrush
- Golf Peaks: https://play.google.com/store/apps/details?id=com.Afterburn.GolfPeaks
- OK Golf: https://play.google.com/store/apps/details?id=com.okidokico.okgolf
- Desert Golfing: https://play.google.com/store/apps/details?id=com.captaingames.golf
- Mini Golf 1000: https://play.google.com/store/apps/details?id=jp.co.wasabiapps.minigolf2
- Golfle: https://play.google.com/store/apps/details?id=com.giantmargarita.golfle
- Daily Golf: https://play.google.com/store/apps/details?id=com.smoothhq.dailygolf
- Mini Golf Journey: https://play.google.com/store/apps/details?id=com.nar.minigolf
- Solo Mini Golf: https://play.google.com/store/apps/details?id=com.sharktotz.sologolf
- Mini Golf Worlds: https://play.google.com/store/apps/details?id=com.rocketjump.minigolf
- Parzle: https://play.google.com/store/apps/details?id=com.farcraklabs.parzle
- Walkabout Mini Golf: https://play.google.com/store/apps/details?id=com.mightyCoconut.walkaboutMiniGolf
- playus: https://play.google.com/store/apps/details?id=club.playus

Other:

- Golf Battle, parents' and users' reviews (Common Sense Media): https://www.commonsensemedia.org/app-reviews/golf-battle
- Golf Clash, parents' guide (Common Sense Media): https://www.commonsensemedia.org/app-reviews/golf-clash
- WHAT THE GOLF? not on Android (Triband support): https://what-the-help.groovehq.com/help/can-i-play-what-the-golf-on-android
- Golf With Your Friends, platforms listed (Backbone): https://playbackbone.com/games/nVLW55z3MQ/golf-with-your-friends/
- Kenney Minigolf Kit (CC0, 125 assets): https://kenney.nl/assets/minigolf-kit
- Kenney Nature Kit (CC0, 330 assets): https://kenney.nl/assets/nature-kit
- KayKit Mini-Game Variety Pack (CC0): https://kaylousberg.itch.io/kay-kit-mini-game-variety-pack
- Godot, using Jolt Physics (edge settings, status): https://docs.godotengine.org/en/4.7/tutorials/physics/using_jolt_physics.html
- Godot Jolt on determinism: https://github.com/godot-jolt/godot-jolt
- Godot forum, physics determinism in 3D: https://forum.godotengine.org/t/can-i-use-delta-rollback-in-3d/97665

In the repo: `engine/README.md`, `docs/decisions.md`, `docs/plans/game-ideas.md`,
`docs/plans/fake-ad-games.md`, `docs/plans/summandos-art-pass.md`,
`.claude/skills/{new-android-app,engine-game,slim-engine}/SKILL.md`,
`engine/summandos/engine-profile.py`, `engine/summandos/game/level.gd` (daily level),
`engine/league-cards/game/chronicle.gd` and `addons/league_android/android_export.gd` (the
jornada link; both in history up to `league-cards/v18`).
