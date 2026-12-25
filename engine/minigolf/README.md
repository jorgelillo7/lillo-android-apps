# Putt Dash ("¿Hoyo en uno?")

A minigolf race for a group of friends, in Godot (`com.jorgelillo.minigolf`). Every day there is
a round of three short holes, the same for everybody; the clock runs from the first putt until the ball
drops. The first round of the day is the official time, and a link carries it (with the ball's
path as a ghost) to the group's chat; friends' links pasted back fill the day's table and race on
your holes as ghosts. No server, no account, no ads, no purchases, the same ball for everybody.

<p align="center">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/01.png" width="180" alt="A windmill hole">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/02.png" width="180" alt="Friends as ghosts">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/04.png" width="180" alt="A lighthouse hole">
<img src="play/src/main/play/listings/en-US/graphics/phone-screenshots/06.png" width="180" alt="A night round">
</p>

Some days the round brings a twist (`game/twist.gd`): mirrored holes, ice, a small cup or night.
The ball's pattern, its trail and the flag are earned by playing (`game/cosmetics.gd`), travel in
the link and never change a shot.

Also: three courses of six holes with bronze, silver and gold times (Meadow, Coast, Sierra),
Normal (the 18 holes in a row with no clock, each against its par, a round left halfway picked
up again), Hole in one (a ladder of eight holes, one putt each: a miss ends the run) and local play
for 2 to 4 on one phone (with the clock or counting strokes). A time on any hole can be sent to a
friend as a challenge. Against the clock your own best run
races you as a ghost, and the card says how far the next medal was; the days in a row show beside
today's time; Normal's scorecard goes to the group as text. Spanish and English.

Study and design: [docs/plans/minigolf.md](../../docs/plans/minigolf.md); design notes:
[DESIGN.md](DESIGN.md); commands: [OPERATIONS.md](OPERATIONS.md); history:
[release-notes.md](release-notes.md); behaviour: `openspec/specs/minigolf/`.

Status: on [Google Play](https://play.google.com/store/apps/details?id=com.jorgelillo.minigolf).

```bash
scripts/godot.sh --path engine/minigolf     # open in the Godot editor and press play
scripts/engine-test.sh engine/minigolf      # tests
```

## Structure

```
game/      hole data and validation (hole.gd), the courses (courses.gd), the pull-back shot model,
           medals and times, today's round, the share code and ghost, progress and the day's
           table, local play, palette, texts, demo friends for screenshots
sim/       the ball: our own fixed-step simulation on the hole's height field and walls
           (docs/decisions.md says why it is not the engine's physics)
view/      the 3D hole built from its data (islets, track, rails, props, sky and clouds), the
           camera, the ball, aim line and ghosts, the avatars, every screen
addons/    lillo_core (link to engine/core) and minigolf_android, which lets a shared link open the game
main.gd    wires them: modes, the clock, input, sharing, the back button
tools/     solve.gd (finds reference runs and medal times), physics_spike.gd (the measurement
           behind the physics decision), sounds, icon, store graphics, smoke test, blender/
           (the landmarks, modelled by script into assets/landmarks/)
tests/     GUT tests of game/ and sim/ and of view/'s screens, HUD, camera and world, each cited by
           openspec/specs/minigolf/
```
