# Lillomon: operations

In open testing on Google Play (see "Play listing"). Commands run from the repo root.

## Test, look, build

```bash
scripts/engine-test.sh engine/lillomon                       # GUT: rules, maps, tiles and the story through main.gd
scripts/engine-shot.sh [--landscape] engine/lillomon /tmp/a.png 3 -- --lang=es --fresh --at=casco,12,9 --screen=team
scripts/engine-export.sh --arm64 engine/lillomon /tmp/lillomon.apk   # signed with Godot's debug key
```

A shot 540 across shows the world's tiles a third larger than a phone does (the zoom keeps an art
pixel on whole screen pixels: 2 at 540 and 720, 3 at 1080, 4 at 1440). To judge the world, shoot it
with `--store` (1080 x 2424).

Screens also include `difficulty`; on `--screen=leader`, `--strike=<element>,<flight>,<mark>[,foe]`
freezes an attack (both 0 to 1), `--sweep=<0 to 1>` freezes the wave of the lead creature's signature, `--evolve=1` grows the creature that is out and `--nearly=1` leaves it one point from its next level. `--state=<state>` starts the fight with both creatures in that state, `--stage=<1 to 6>` with the player's figures that far up and the foe's down, `--face=up|down|left|right` with `--at` turns the player and presses the action (`--at=canada,26,2 --face=up` is the bramble's menu; `--breath=<n>` leaves the party that much breath, `--hp=<n>` the first of it that much health at most, and `--pad=1` shows a controller's focus ring), and `--team=a,b,c` on the team screen fills the party. `--screen=techniques --of=<species> --level=N` opens the picker of any creature. A switch with no
value other than `--fresh` is written `--name=1`.

Options after `--`: `--lang=es|en`, `--fresh` (ignore the saved game), `--at=<map>,<x>,<y>`,
`--starter=<species>`, `--level=<n>`, `--stamps=<stamp>,…` with `--seen=<map>,…` (a game that far into the story: its goal line and the places its map shows), `--hall=<backdrop>` (the hall of `--screen=leader`), `--rematch=<trainer>` (today's rematch is theirs; with `--screen=ask --who=<trainer>`, the question) and `--screen=<name>`. Screens: `elements` (the chart; over a fight,
`--screen=wild --open=elements`), `swap` (the question after a capture with the team full, `--pick` for
its box), `battle`, `wild` (`--foe=`,
`--known`, `--play=<choice>`), `rematch`, `leader` (`--foes=<species>:<level>,…`, `--foe-hp=<n>`, `--play=<choice>`
plays one turn), `offer`, `dialog`, `team`, `summary`, `techniques`, `box`, `bag`, `bestiary`,
`entry` (`--entry=<species>`), `shop`, `pass`, `board`, `demo`, `welcome` (Aunt Tere's introduction),
`pachanga` (`--at=alovera,30,24 --won=<n>`, a run that plays itself up to there; `--until=fight` goes into the
next fight) and `photo`; `--pachanga=<n>` is a record of that many in a row.

They are read by `staging.gd`, the script of `staging.tscn`, which `scripts/engine-shot.sh` runs in place of
the game's own scene; the package leaves both out, so the game a player installs takes no options.

## Before sending a build

1. `scripts/engine-test.sh engine/lillomon`.
2. `scripts/emulator.sh start --headless`, then `engine/lillomon/tools/smoke_test.sh`: the exported
   APK installed clean, the opening played to the first fight, the team screen closed with back,
   the game killed and continued, then turned sideways. Read its screenshots in
   `build/smoke-test/lillomon/`: a tap that misses still passes. `scripts/emulator.sh stop` after.
3. Bump `version/code` and `version/name` in `export_presets.cfg` and `config/version` in
   `project.godot` (the closing screen and the feedback message show it), and add a row to
   `release-notes.md`.

To try a late point of the demo on the emulator without playing up to it, write a save and put it
there, then play from the terminal:

```bash
python3 engine/lillomon/tools/stage_save.py /tmp/s.cfg realsitio 7 9 10 aprendiz_1 aprendiza_2
engine/lillomon/tools/stage_save.sh /tmp/s.cfg
engine/lillomon/tools/drive.sh up up a wait 2 key DPAD_DOWN key ENTER shot /tmp/now.png
```

Right after the emulator boots another app can take the screen from a game started by hand; the
smoke test checks the game is in front.

**Nothing borrowed.** Before it ships, every new creature (name, look and idea), technique name
and battle line, in Spanish and in English, is checked against the big creature franchises'
lists; a match or a near-match is renamed or redrawn. Technique ids in `game/techniques.gd` are
internal and stay when a name changes, so saved games keep working.

## Play listing

In open testing on Google Play: anyone joins from the
[store page](https://play.google.com/store/apps/details?id=com.jorgelillo.lillomon) or
`https://play.google.com/apps/testing/com.jorgelillo.lillomon`. A new version goes up from the Mac
with `scripts/engine-release.sh engine/lillomon --track beta`, plus
`--listing` when its texts or images changed. Its builds skip internal testing, so the move to
production takes them from open testing:
`gh workflow run release.yml -f app=lillomon -f action=promote -f from=beta -f track=production`. The listing is in
`play/src/main/play/`: texts, icon, feature graphic, 6 phone and 6 tablet screenshots in Spanish and
English, and the release notes. To redraw the graphics:

```bash
.venv/bin/python engine/lillomon/tools/art/icon.py --cut           # the mascot's close-up, cut again from tools/art/source/icon/ (without --cut: a new billed drawing)
.venv/bin/python engine/lillomon/tools/generate_icon.py            # assets/icons/ and store/play-icon-512.png
engine/lillomon/tools/capture_store_screenshots.sh                 # store/raw[-tablet]/<locale>/, every shot from a new game and the foldable set
engine/lillomon/tools/capture_store_screenshots.sh --foldables   # only store/raw-foldable/<locale>/ (3)
.venv/bin/python engine/lillomon/tools/generate_store_assets.py    # play/src/main/play/listings/
```

What Play Console asks for the first time, all by hand (the API cannot create an app):

| Form | Answer |
|---|---|
| Package name | `com.jorgelillo.lillomon` |
| App or game | Game · category **Role Playing** · Free · default language Spanish (Spain) |
| Privacy policy | `https://jorgelillo7.github.io/privacy/lillomon/` |
| App access | All functionality is available without special access |
| Ads | No |
| Content rating | IARC questionnaire, category **Game**. Violence: **yes**, between fantasy creatures only, never against people: cartoon pixel art, turn-based, no blood or wounds, a beaten creature faints and is healed; no fear content, sex, nudity, crude language, drugs, alcohol or tobacco. Themes of gambling: **yes**, not prominent (the stall's back room, `game/back_room.gd`: creatures put up on the result of a fight against its owner, with no money, no chance to buy in and no betting words); no purchases; users can't interact, chat or exchange content in the game; no location shared. Result: PEGI 3, ESRB Everyone, USK 6, Brazil L, Gmedia 16, IGRS 18. Answer it again when a version adds something the answers do not cover |
| Target audience | 13+ (13–15, 16–17, 18+), as the other games: under-13s bring in the Families policy |
| Data safety | **No data collected, no data shared.** No internet permission and no other permission. "Send feedback" hands a text to the phone's share menu for the player to send themselves: nothing goes to the developer from the game. Data encrypted in transit: not applicable. Deletion request: not applicable (nothing leaves the phone) |
| Advertising ID | No |
| Government, financial, health, news | No / no financial features / no health features / not a news app |
| Store listing | `play/src/main/play/listings/<locale>/` |
| Release notes | `play/src/main/play/release-notes/<locale>/default.txt` |
| Category and tags | Role Playing; tags Adventure, Casual, Turn-based role-playing |

The first open test needed three things by hand after the upload: the API only creates a draft on an
app never published ("Only releases with status draft may be created on draft app"), so the draft was
sent for review from Publishing overview; once approved, the track's device segment showed paused
("Este segmento está en pausa"), and resuming it is a change of its own that goes for review too.
Until it is resumed and approved, the testing link answers "App not available".

The saved games are in the device's backup (`user_data_backup/allow=true`), which the privacy page
says; a change to that setting changes the page too.

## Balance

```bash
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd -- normal        # the route
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd -- hard naive 20 # one difficulty, one bot, so many games a starter
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd -- second few normal hard 60   # the route to Sole and how often she is beaten; "few" walks past whoever stands off that road
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd -- partidazo     # the Big Match, as a team arrives and at 38 to 44
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd -- andariegos    # the three legendaries against a team as the story leaves it
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd -- justas 40     # the Frying Pan Jousts (add a knight's id for that knight alone): each knight against every group that can ride, a sitting beside a day of a beaten list, the whale in a team beside each Wayfarer
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd -- antiguos rests 100 60   # the six at 60 with a rest after every one, two or three
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd -- duel          # each trainer
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd -- keepers 300   # every Stampkeeper and the road east, against a team that uses its usual three
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd -- dojos 200     # leaders, Last Stage, champion and Jousts, for a team without and with the best technique of the masters met by then (or ids, "stage", "jousts", "champion")
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd -- dojos picks   # which technique of each master every creature would take
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd -- pachanga 300  # whole runs of the Pachanga by difficulty, team and level (or `pachanga 100 3 normal at=60`)
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd -- rematch 1     # the daily rematch by level, its strongest one level under the player's
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd -- champion      # trained teams of six, at level 50 and 60, against Luisín
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd -- audit         # each starter against each trainer, coins, who speaks
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd -- audit normal turns hilaria   # what one fight's turns are made of
```

Two bots play under the real rules (wild levels, treats, the vet's fee, prizes): `naive` always
uses its hardest hit; `thinker` changes creature on a bad matchup, spends only the strength a
knock-out needs, works on the figures and eats when hurt. The gap between them is what thinking is
worth, and a change to a fight rule is judged by it. The route prints the level each trainer is met
at; `MEETS` in the tool, the teams `duel` and `audit` use, is kept near those. A trainer added to a
map goes into the tool's `TRAINERS` (or its stamp's list in `ROAD`), in the order the map gives them.
One added to a road already in balance carries `"pays": 0.1`: a road with eight more of them at the
whole prize lifts its leader's win rate by up to thirty points, and at a tenth by no more than six, so compare the route with and without them.

- **The route** (`easy|normal|hard`, optionally `naive|thinker`): for each starter, wild fights, lost
  fights, coins and levels at each gate. On normal the naive bot reaches the stamp after about
  seven wild fights and one lost fight, most often to the leader; on tough after three to five lost.
- **`duel`**: the share of fights each bot wins against each trainer with the team a player has
  there (`MEETS`). On normal the naive bot wins nine in ten against the first trainers and about
  four in ten against the leader; the thinker about seven in ten. On tough the leader is one in
  nine and about half: the aim normal had while she stood at level 12, where a player who only
  pressed the hardest hit met a wall at the first stamp. `audit` gives the same by starter; the
  three stay within twenty points of each other on normal. A third bot, `rester`, rests before
  every hit: it must stay under the thinker, or resting has become the whole answer.
  `hilaria+chivasco` is the leader met with La Cañada's fire creature in the team, in the place
  of Parlotín. It lifts the thinker to about nine in ten on normal. It does not help the naive
  bot, which never brings a creature out by choice and has lost a sturdier third one: in `duel`
  it wins about three in ten where it won four, and `audit` gives Cangrillo 2 in a hundred
  against 36 and Lagarroca 7 against 44; only Chispín, with no other answer to her team, rises
  (26 to 72). A Chivasco is a tool for whoever switches, not a free gain. On tough it is the way through for whoever began with Chispín, whose lightning the
  leader's earth stops: `audit hard` gives that starter none in a hundred and a third without it,
  and about four in ten and six in ten with it. The rival's second fight is met with the others
  three levels under the starter, as the route has them by then: he rises with the best creature,
  so on tough it is the fight the thinker loses most (one to two losses a game). The route
  played by the tool ends at the first stamp; the trainers past it (`BEYOND`, the Vega del Jarama)
  are met only in `duel`, where on normal every bot wins at least eight in ten.
- A technique's second strength opens at level 8 and its third at 26
  (`LillomonTechniques.RANK_LEVELS`): the second is in hand before the first leader, whose team
  stands at 11.

- **A leader met for a stamp, by whole routes.** Played as written, a team that fights everyone on
  the road reaches each leader with five creatures, healed, its first at the level of the leader's
  strongest or over it (19 against Sole's 15), while the rest of the leader's team stands 3 to 8
  levels under and mostly in first forms: both bots won 100 of 100 from Hilaria to Casimiro on every
  difficulty. So a leader may carry `harder` in `game/maps.gd`: levels added to the team for that
  fight on normal and on tough, and to its strongest apart (a negative number holds it back). Gentle
  adds nothing. Nothing follows the player's level: tried, it sent the player to train while the
  leader followed (Sole 31 of 100 on normal).

  Won of 100 tries by the bot that thinks, 30 games a starter: the whole road (`normal thinker 30`)
  and the road that walks past whoever stands beside it (`normal thinker 30 few`; `to=8` ends either
  at the leader met with eight stamps). The lowest starter of the three in brackets.

  | Leader | Added, normal | Normal: whole, short | Added, tough | Tough: whole, short |
  |---|---|---|---|---|
  | Hilaria | nothing | 100, 100 | nothing | 100, 100 |
  | Sole | nothing | 100, not run | nothing | 100, not run |
  | Máximo | 3, a tin snail for the alley cat | 91 (77), 83 (62) | 4, his strongest 3, the snail | 79 (56), 61 (37) |
  | Amparo | 2, her strongest 3 | 94 (91), 79 (67) | 2, her strongest 3 | 56 (42), 48 (38) |
  | Fulgencio | 3 | 88 (77), 91 (83) | 3, his strongest 4 | 86 (77), 81 (77) |
  | Casimiro | 3 | 79 (67), 77 (62) | 3 | 71 (50), 71 (62) |
  | Candela | nothing | 94 (91), 94 (83) | nothing | 94 (83), 91 (83) |
  | Reme | 1 | 94 (83), 97 (91) | 1 | 73 (56), 67 (48) |
  | Rubén and Fabio | 1 | 91 (83), 88 (77) | 1 | 67 (56), 61 (45) |
  | Sereno | as written | 83 (67) | as written | 71 (56) |
  | Elvira | as written | 56 (38) | as written | 62 (53) |
  | The President | as written | 88 (83) | as written | 61 (45) |
  | Luisín | as written | 43 (36) | as written | 41 (32) |

  The starter moves a leader more than the difficulty does (Amparo on tough: rock 100, lightning
  42), and a level is not a small step: the step is the form it brings. Amparo's team three up
  gives 55 where two up gives 100, when her swift becomes a jet; Máximo's tower grown at 23 leaves a
  lightning starter at 29 on tough, so his strongest is held at 22. Where the next step fell
  through the aim (75 to 90 on normal, 50 to 75 on tough, no starter under 55 and 28) the softer
  one was kept: Amparo and Reme on normal, Fulgencio on tough. Hilaria and Sole are as they were,
  and stay at 100 for a team that has fought the whole road: a small team reaches them (`grade`:
  three creatures at 10 and at 14), and for it two levels more on Hilaria left the bot that thinks
  1 fight of 100, and one more on Sole took it from 49 to 24 on normal and from 27 to 4 on tough
  while the short road still read 94. The short road's figures were taken with Sole two levels up.
  Thirty games move a cell about ten.
  What is fought again (the trials of the board, the Last Stage) keeps the written team.

- **What the bots do with the fight's later rules.** Every bot picks by `LillomonBattle.damage`,
  which holds a reaction, so it ends a state when that is its hardest hit. `builder` carries
  Fichar when it knows it (else the mark one of its own hits reacts with, else the newest) and uses it when
  the hit after it reacts or the state pays for the turn (`_sure_mark`). Against a leader that
  calls its moves, the bots that think read the call where they used to guess, and rest for
  nothing on a turn with no hit in it. The gift of a temperament acts by itself, but the tool's
  teams and every trainer's creatures are early birds: only wild creatures, the back room's and
  the three born with theirs bring the other two, so `duel` and `trials` say little about them.
  A change to any of these is judged against the same mode run on `master` with the same counts:
  the tool is seeded, so an unchanged rule gives the same figures, and a cell of 40 fights still
  moves 15 points when anything reshuffles its dice.

- **What the masters add** (`dojos 200` for the leaders, `dojos 100` for the rest): fights won of 100
  by the bot that thinks, the mean of the three teams, without a master's technique and with the best
  one for each creature, of those taught by then. The team is taught again for each leader, and a
  lesson is kept only when it wins more, so this is the most a player gets from it.

  | Against | Normal | Tough |
  |---|---|---|
  | Máximo | 80 → 84 | 65 → 74 |
  | Amparo | 89 → 90 | 47 → 53 |
  | Fulgencio | 98 → 98 | 94 → 94 |
  | Casimiro | 58 → 67 | 34 → 45 |
  | Candela | 54 → 63 | 17 → 22 |
  | Reme | 67 → 79 | 45 → 60 |
  | Rubén and Fabio | 86 → 87 | 62 → 64 |
  | The Last Stage in a row, at 42 | 36 → 48 | 12 → 15 |
  | The same at 44 | 81 → 80 | 51 → 54 |
  | The seven knights | 73 → 76 | 70 → 73 |
  | The champion at home, at 60 | 28 → 26 | the same fight |

  Reme's rise is the rock starter alone, the worst match of the road (18 → 55), taught lightning. The lists
  were tuned, not the leaders: a technique that covers, hits hard or strikes twice against a team's
  weakness moves a leader 20 points when a whole team carries it. Left out for that: Limadura and
  Quitamiedos (Máximo, Casimiro), Acecho (nearly every creature took it), Parapeto (the Last Stage
  22 → 65) and Bolardazo (Rubén on tough 20 → 62). These bots choose a lesson by the hardest hit, so
  they say nothing of the states Nela teaches.

- **The Pachanga** (`pachanga 300`): runs of 100 that finish each round, by the bot that thinks, with the
  water / rock / lightning teams (their mean in bold), and the fights won in a row by the median run. At
  60 the whole team is at the highest level; at 55 and 50 the first is, and the rest two under: 50 is a
  player who has just won the Lillostela. The friends are always at 60.

  | Difficulty | Level | Round 1 | Round 2 | Round 3 | In a row |
  |---|---|---|---|---|---|
  | Normal | 60 | 85 / 24 / 58 (**56**) | 54 / 1 / 16 (**24**) | 7 / 0 / <1 (**2**) | 21 / 7 / 14 |
  | Normal | 55 | 2 / 0 / <1 (**1**) | 0 / 0 / 0 (**0**) | 0 / 0 / 0 (**0**) | 6 / 4 / 5 |
  | Normal | 50 | 0 / 0 / 0 (**0**) | 0 / 0 / 0 (**0**) | 0 / 0 / 0 (**0**) | 4 / 3 / 3 |
  | Tough | 60 | 66 / 8 / 22 (**32**) | 16 / 0 / 1 (**6**) | <1 / 0 / 0 (**<1**) | 14 / 6 / 7 |
  | Tough | 55 | 0 / 0 / 0 (**0**) | 0 / 0 / 0 (**0**) | 0 / 0 / 0 (**0**) | 5 / 4 / 4 |
  | Tough | 50 | 0 / 0 / 0 (**0**) | 0 / 0 / 0 (**0**) | 0 / 0 / 0 (**0**) | 4 / 3 / 3 |
  | Easy | 60 | 99 / 68 / 85 (**84**) | 96 / 27 / 64 (**62**) | 50 / 0 / 9 (**20**) | 28 / 15 / 21 |
  | Easy | 55 | 23 / <1 / 8 (**10**) | 2 / 0 / 0 (**<1**) | 0 / 0 / 0 (**0**) | 7 / 5 / 6 |
  | Easy | 50 | 0 / 0 / 0 (**0**) | 0 / 0 / 0 (**0**) | 0 / 0 / 0 (**0**) | 5 / 4 / 4 |

  The team counts as much as the round. The bot keeps its usual techniques, early birds only and no
  master's lesson, and picks who opens by the matchup: what a prepared team does is not measured. The
  knobs are `LillomonPachanga.ROUNDS`, `TOUGH` and the friends' sets.

Run both after changing a team, a reward, a price or a rule of the fight.

The champion (Luisín, map `luisin`, npc field `champion`) is outside all of this: six final forms
at level 60 played as on hard, a side visit nobody has to win. He has no `team`, so the audit, the
duels and the trainer tests leave him alone; losing to him heals the team in his room.

- **Catching.** The chance is the species' figure × 1.4 × the treat (seeds 1, popcorn 1.35) × 1.25 when nobody
  of the player's fell, kept between 5 and 95 %, plus 15 points for each treat its kind ate for nothing
  (`LillomonBattle.FED_PULL`). A usual one (0.40) joins 56 to 94 times in 100; a place's rare one is one meeting in 20,
  which is why what it ate counts: at 0.20, with popcorn and a clean win, 47, 62, 77 and 92.

- **The back room** (`playthrough.gd -- backroom [fights] [teams]`): fights won of 100 on normal, by a team that puts
  up the first creature he takes and by one that looks at all five and takes the best pairing: 27 and 41 at
  level 12, 27 and 29 at 25, 20 and 33 at 40. Choosing is where the fight is won, not lowering the rush. Three
  rules keep it honest and are not to be loosened: taking his rare one closes the matter (kept open, winning
  one's own back would be a free try at a rare one every day), his offer does not change while he keeps
  something, and the day is written before the fight (a losing one could be closed and tried again).

- **La Subterránea** (`playthrough.gd -- under`, right after the first stamp): bots that heal lose 0.0 to 0.1
  fights there, the careless one 0.5 to 0.8 to each trainer. The mask's quarter of the foe's breath moves
  the share of fights won by one to four points at every level; a fixed four did nothing late.

## Names

Every new technique name, in both languages, is checked before it ships:
`python3 scripts/check_names.py --from-gd engine/lillomon/game/techniques.gd` (or the names as
arguments). It fails on any Pokémon move name (Spanish, Latin American Spanish, English) or Golden
Sun ability name, and names must also read clearly to any player.

A creature's design is compared by hand, since no script sees it: a silhouette or an idea that is one
of the genre's known ones is dropped, however local its name (a dog of thunder, a tortoise with a grove
on its shell, a steam engine with a face, a creature made of keys).

## Maps and art

- Maps are the rows of characters in `game/maps.gd` (legend at its top); a new standing thing is a
  letter in `view/tiles.gd` and a drawing in `tools/generate_tiles.py`. A map's `looks` gives a letter
  another picture there, `paving` lays a pattern of its own on its squares (`assets/tiles/`), and `dry`
  turns its grass to straw.
- Every generator drawn by code takes its ink, its shared colours and its finishes from `tools/kit.py`.
- What stands among the walkers with openings to pass through (a gate, a tower) goes in the map's `over` with its
  `foot`; `@` marks where it is in the way. `tools/generate_torrejon.py [name ...]` draws the monuments of the park,
  Torrejón's square and station, its flats, museum, house of culture, Casa Grande, ponds, obelisk and bronzes, and the iron bridge. `tools/generate_rivas.py [name ...]` draws the lagoon of Rivas and, of its town, the town hall, the house of culture, the auditorium, the blue hall, the parish of rusted steel and the steel lookout. `tools/generate_terraces.py [name ...]` draws the pairs of terraced houses (`adosados*_6`: same size and doors, so any stands where another does). `tools/generate_countryside.py [name ...]` draws the vegetable rows, the other houses of the riverside estate, the church of Los Hueros and the roundabout of the little aeroplane. `tools/generate_paracuellos.py [name ...]` draws Paracuellos,
  the view from it, El Avalón's dome, the castle hill, the scrub and the Viveros bridge.
- A map on dry country carries `dry` (its grass turns to straw, or to a burnt slope with "gold"), `around` "scrub"
  (broom past its edge in place of woods) or "pines" (open rows of its own `T`), `gravel` (its sand is pale gravel), `paving` (a pattern of `assets/tiles/` on its squares) and `view`
  (where an upright screen looks further west). `$` is ripe
  wheat, which carries on to the horizon.
- A trainer added to a road already in balance carries `pays`, the share of the usual coins and experience they are worth.
- `tools/generate_coslada.py [name ...]` draws the landmarks of Coslada, `tools/generate_lossantos.py [name ...]` the hills, gullies and villages south of the river, and `tools/generate_feria.py [name ...]` the rides and booths of the fair.
- `lights` on a map gives it coloured glows after dark, `{at, wide, tint}` in tiles; lamps bring their own.
- A face `^` three tiles high shows its top, its middle and its foot, which is where the beds of `carcava_estratos` fall whole.
- `tools/generate_east_obstacles.py` draws what is in the way on the road east (the drift of sand and its beach hut in Alovera, the bank under the play ship and its bollard in Azuqueca, the stuck door of Guadalajara). Each opens for an element, hides a small prize and nothing else, and is gone once opened.
- `tools/generate_madrid.py [name ...]` draws what stands by the lake and in the Puerta del Sol, the bulbs of the fair
  and the person who stands still for a living.
- Tiles, the things on the ground (lamp, statue, cedar…), people, marks, the icon and sounds:
  `tools/generate_*.py` (`.venv/bin/python`), drawn by code. The icon's scene is drawn by code round the mascot's
  close-up, `assets/icons/source/parlotin_bust.png` (`tools/art/icon.py`, Gemini; the folder has a `.gdignore`, so it
  is not imported or shipped).
- People: a map's `actor` names a walking sheet in `assets/actors/`; whoever fights also has a
  figure for the fight under the same name in `assets/trainers/`, and a portrait in
  `assets/portraits/` under their id, their `name` or their actor (a test holds every trainer to
  the three).
  `generate_actors.py --sheet out.png` shows the whole cast side by side.
- Town maps (`LillomonTown.MAPS`) end in a ring road and blocks of flats past their edge, and their
  roads get lines and crossings by themselves; a country map ends in woods, or in ripe wheat (`$`) that
  goes on to the horizon.
- What hangs over the walkers (a bridge, a canopy) goes in the map's `over`, read by `view/world.gd`; it may
  start past the map's edge and blocks nothing. `#` is the bank under a bridge, which nobody climbs.
  `tools/generate_street.py` draws what several places share, `tools/generate_vallecas_places.py` the five of Vallecas,
  `tools/generate_vicalvaro.py` the three between Coslada and them.
- Creatures, portraits, buildings, backdrops and the cover: `tools/art/*.py`, drawn by Gemini and
  billed per image. The cover and the portraits are kept as drawn in `tools/art/source/` (outside
  the game); the portraits are enlarged from there with their lines kept sharp, and `portraits.py --recut`
  makes them again with no new image (a new one's `.import` takes `compress/mode=1` at 0.9). `buildings.py` also draws the few standing things too rich
  for code (the sculpture, the playground), into `assets/objects/`. `by_code.py` makes the changes code adds to a few creatures; run it after
  drawing any of them again. `poses.py` draws each creature's
  fighting poses from its own picture, one sheet of four frames a creature, kept in
  `tools/art/source/sheets/`; `poses.py --cut` cuts them again with no new image. `backs.py` does the
  same from behind, for the player's side of a fight (`assets/creatures/back/`): the creatures a
  player can have before the first stamp have one, and any other shows its front there.
  `both_sheets.py` draws both sheets, front and behind, in one image at the price of one.
  `trainers.py` draws the people who fight whole, from their portraits, into `assets/trainers/`
  under the name of their walking sheet. `scenes.py` keeps the backdrops and both covers as drawn
  in `tools/art/source/`. A prompt never names an existing character; every new creature is checked by
  eye against the known ones of the genre before it is kept.

## The real places

The maps follow Coslada's street map (OpenStreetMap), west to east; keep the order when a map changes
(`scripts/place_map.py` draws the real places on the map, `scripts/commons_refs.py` fetches photos of one).

| Map | Real place | Where it really is | Leads to |
|---|---|---|---|
| `granja` | invented farm | north of the Humedal in the game only | `humedal` |
| `humedal` | Parque del Humedal: on the old Laguna del Esparragal: a wood of Aleppo pines, paths of pale gravel, meadow, and a lagoon among reeds with a rim of cracked mud. The boardwalk over it, the thatched bird hide, the storks' nest on its post and the kite in the pine are the game's, and so is water all year: the real pool comes and goes. El Naturalario, the nature centre, is a low pavilion of glass between leaning white posts; its place on the north edge is the game's | the south-west | `puerto` (north-west), `ambroz` (west, with the ninth stamp), `elcerro` (east, with the first stamp) |
| `elcerro` | Parque de El Cerro: a low hill of stone pines and scattered shrubs, the summer pool, the football ground. The shape of the pool is a guess | south of Valleaguado, between the Humedal and the hospital | `valleaguado` (north), `humedal` (west, with the first stamp) |
| `puerto` | Barrio del Puerto; south of its street the Parque del Olivo, with its lake and the old olive, and the velodrome | north-west of the Humedal, west of the station | `casco` (east) |
| `casco` | Plaza Mayor, bare, with the round town hall and its arcades; south of it the church of San Pedro y San Pablo, brick with a plain tower and its bells in an open cage (really west of the square) and Coslada Central | the centre-west | `valleaguado` (east) |
| `valleaguado` | Avenida de José Gárate with La Mujer de Coslada on her roundabout at its west end, a kilometre east of the Plaza Mayor and the first thing met coming from it; south of it the library, the lake of La Rambla with its deck and its steps and its shopping centre (El Estanque, a made-up name); north of it the sports centre; the railway goes over the avenue at its west end | the centre and north-east | `estacion` (north), `canada` (east), `elcerro` (south) |
| `estacion` | Barrio de la Estación: the station called San Fernando, which stands in Coslada, the old station house, the warehouses to the west | the far north-east | `canada` (east, by the north end of the drove road), `berrocales` over the Viveros bridge (north-east) |
| `canada` | Cañada Real, a drove road (its milestones and its pond are made up), with flats on Coslada's side and the Hospital del Henares to the south, with the block of dark rock and the two masts of its entrance | runs north to south between Coslada and San Fernando; the game crosses it going east | `valleaguado` (west), `estacion` (north), `realsitio` (east) |
| `realsitio` | Plaza de España (the front of the Royal Cloth Factory, today the town hall, cedars, olive trees, the round steps) to the west; Calle de la Libertad with the weavers' houses of brick and flint; Plaza de Fernando VI with the king among cedars; the ring road, the irrigation channel, the Paseo de los Chopos between its plane trees, the Huerta Grande and the Jarama | the east | `trebol` (north, by the ring road) |
| `trebol` | north of Plaza de España: the library, an old house of the factory's kind with boxes of glass over its roof and a volume of wooden slats behind (drawn after photographs, not named); a theatre (a front of the game's own, drawn by code, after no real one and named only "teatro"); Plaza del Trébol with its fountain (OpenStreetMap gives the square; its basin of three leaves is drawn from the name, after no photograph); a park with swings (OpenStreetMap has one named after the first of May); weavers' houses along the street. Which stands beside which is the game's arrangement: in life the library and the theatre are a street from Plaza de España and the square of the clover 200 m north-east of it, and none is reached by the ring road | north of the Real Sitio | `realsitio` (south) |

The second stretch, from San Fernando over the Jarama, by OpenStreetMap, the IGN's topographic map and photographs:

| Map | Real place | Where it really is | Leads to |
|---|---|---|---|
| `vega` | the Vega del Jarama where the Henares joins it, with the footbridge and the high-speed viaduct. The river is crossed above the meeting in truth and below it here | between San Fernando (west bank) and Mejorada (east bank) | `lagunas` (east) |
| `lagunas` | Lagunas de la Presa del Henares and the picnic ground beside them: weir, bird hide; the high-speed viaduct goes over its south road | north of the town, by the Henares | `mejorada` (south), `puente` (north) |
| `mejorada` | Plaza de España with the old town hall, the parish church and the yellow fountain; the scrap cathedral at the top of its red steps, some 330 m south of the square. South of the last road a street of houses before the river, five rows the map did not have: the game's own, where in life the town ends in fields before the Jarama | the town | `olivar` (east), `catedral` (its door), `riosur` (south-west, the jetty) |
| `olivar` | the Olivar Grande. Its tool shed and the ditch are invented | about 1.2 km east-south-east of the square | `mejorada` |

`catedral` is entered from the town; its inside, the crypt and the workshop are invented. The game never names
who built the real one.

The third stretch, south to north and then east, by OpenStreetMap, the park's own plan (drawn with north on
the left) and photographs on Wikimedia Commons:

| Map | Real place | Where it really is | Leads to |
|---|---|---|---|
| `puente` | the iron bridge of the Soto de Aldovea (its date was not confirmed and is not told), one span of 40 m with a cage of lattice. It is painted rust red today; it was grey before | on the old Loeches road, south of the town and beside the park | `torrejon` (north) |
| `torrejon` | the centre: Plaza Mayor with the town hall on its north-west side and San Juan Evangelista on its north-east, its fountain (the game's usual fountain, not drawn after the real one), the two bronze figures on their bench beside it (drawn after a photograph of two bronze figures on a bench by a fountain of the square; that they are the statue the map names there is deduced, not written anywhere) and arcaded flats (white piers, two white floors behind long iron balconies, a brick top floor) to its sides, after photographs; Parque Central to the north with its lake and island (the map gives the lake and the island, no photograph: the lake's look is plain); the station 430 m south with the city museum east of it (half its front glass, a narrow brick tower, a brick wing with pale panels, after a photograph). Three bronze musicians by a bench stand on the street between the square and the station: the sculpture is in a photograph, where in the town it stands was not found, so its sign names no street. Streets past its west, south and east edges, country past the north | the centre; one step from the square to the tracks in the game | `torrejon_este` (east, both roads), `torrejon_oeste` (west), `avalon` (north), `puente` (south) |
| `torrejon_este` | the east of the town: the house of culture, which holds the theatre and the library (wide pink panels with thin green lines under a block of pale concrete with three tall green panels, after the one photograph found; its doors are plain, the photograph does not show them), brick flats of four floors with awnings, a pond with a jet (a pond like it is photographed in one of the town's parks, which one is not said, so it has no name here), and the strip of Parque del Ferrocarril beside the line (name and place from the map, nothing of its look). The upper road is the one that becomes the bike lane, and its way out asks for the Cliff Stamp; the lower road goes to the park and asks for nothing | 400 to 500 m east of the square | `torrejon` (west, both roads), `garena` (east, above), `parque` (east, below) |
| `torrejon_oeste` | the west of the town, a dead end: the Casa Grande (a long front of two floors in old brick with panels of rough stone, a hipped tile roof with two tall chimneys, ivy on its left corner, after a photograph), the market (place from the map; no photograph found in the categories searched, so it is the plain market shed of the game and its sign says nothing of its look), Parque de las Marquesas (name and place from the map only), a park with swings, and south of the road the openwork white obelisk in its ring of jets (after a photograph, 387 m west and 361 m south of the square by the map; nothing is written on its base) | 250 to 450 m west of the square | `torrejon` (east) |
| `parque` | Parque Europa: the tower alone in the south-west, the gate of Berlin in the north-east, the mills north of the lake, the bridge of two towers across it, the gate of Alcalá and the tower of Belém on its west bank, the clock house and the ship on its east | 1.7 km south and 2 km east of the square | `torrejon_este` (west) |

The fourth stretch, up to Paracuellos and down to the river, by OpenStreetMap, the region's street plan and its
photograph from the air, and photographs on Wikimedia Commons:

| Map | Real place | Where it really is | Leads to |
|---|---|---|---|
| `avalon` | the Camino Alto by the hamlet of El Avalón: wheat, the M-50 across it, and a radar under a white dome 12 m high. No photograph of the dome was found: its panels are a guess. The aeroplane on the roundabout is the game's joke | between Torrejón and Paracuellos | `torrejon` (south), `paracuellos` (north) |
| `paracuellos` | Plaza de la Constitución: the town hall on its north side with the gable, clock and bell, San Vicente Mártir at its east with the tower twice its nave, the Calle Real past both; the viewpoint of pines to the west and from it, all the valley: the Jarama, the runways, the terminal, the four towers of Madrid. The round tank over the Calle Real is drawn plain, with no name. East of it the Calle Real turns down to Miramadrid, the new quarter 1.5 km east of the old town (OpenStreetMap names it and has a library, municipal offices, schools and parks in it): an avenue, flats, the library, twin houses, a park with swings. No photograph of it was found: every building there is an existing picture and the arrangement is the game's | the west tip of a dry plateau at 688 m; Paracuellos has no train | `avalon` (south-east), `cuesta` (south-west) |
| `control` | invented: the retired control room of an airfield | on the square in the game only | `paracuellos` |
| `cuesta` | the bare slope under the town and the hill of the castle of Malsobaco, its top cut flat | south-west of the town | `berrocales` (south) |
| `berrocales` | Los Berrocales, an estate among pines, and the Viveros bridge: cut stone and round arches, rebuilt in 1569. Two arches are drawn; how many it has was not checked | east of the Jarama; the bridge is 3 km further south, north-east of the Barrio de la Estación | `estacion` (west, over the bridge) |

The fifth stretch, along the railway to Alcalá, by OpenStreetMap, the railway map and photographs on Wikimedia
Commons:

| Map | Real place | Where it really is | Leads to |
|---|---|---|---|
| `garena` | the cycle lane beside the tracks, the Torote stream half way (where one town ends and the other begins), the railway over the lane beside it (which side of the track the old road runs on is deduced from the two towns), warehouses and the halt of La Garena. The stopped train is the game's joke, its colours invented | 10 km of road between the two towns | `torrejon_este` (west), `alcala` (east) |
| `alcala` | the station with the Laredo mansion beside it to the north; under it Calle Mayor between its two arcades, the Magistral with its tower and, south-west of it, the Puerta de Madrid; to the east Plaza de Cervantes (bandstand, the town hall on its west side, the tower left of Santa María at its south end) and the old college's front beyond; in the middle of the square, between its trees, a bench with two bronze figures (in life it stands on Calle Mayor), drawn after a photograph and not named. East of the college, the colleges' street: the brick library that was a barracks, a college with a stone doorway and a bell gable, a low hermitage with a sundial, a college with a brick tower and a slate needle, a church front of three arches, all five drawn after photographs on Commons; which stands beside which is the game's, not the town's: in life the tower's college and the church stand south of the square, the hermitage and the doorway's college 300 m east of it, the library 190 m east and 150 m north. The fountain of that square is the game's usual one; the flats and houses are existing pictures. Shields, the writer's statue, the memorial by the station and the theatre court are left out | the old town, 1 km across, and the colleges east of it, in 70 tiles | `palacio` (west), `complutum` (south-west, through the gate), `isla` (south-east), `claustro` (the college door) |
| `palacio` | the archbishops' palace over its bare square, the convent of the Bernardas beside it (1613) and the wall with the arch of San Bernardo. Sixteen towers of the wall are left in life, six are drawn, all in one straight line; the palace's shield is left plain; the storks on every tower and the orchard are the game's | north-west of the Magistral | `alcala` (east) |
| `claustro` | the main court of the college: three storeys of arches round a paved floor and its well. The rings of its floor are a guess | behind the front | `alcala` |
| `complutum` | the Roman town: the forum's paving and columns, the Paredón del Milagro, the painted house under its roof, the mosaic of the fishermen (in life 600 m north-west of the forum), flats at its edge | south-west of the town | `alcala` (north), `galerias` |
| `galerias` | invented, but for the vaults under the forum | under the ruins in the game only | `complutum`, `cerros` |
| `isla` | Isla del Colegio: a bend of the Henares that points south, the mill channel with its sluice house, the wooden play castle, the bare clay cliffs over the far bank | south-east of the town | `alcala` (west) |

In the park a tile is about 1.13 m: a monument is drawn at 0.65 to 0.95 of its height there, but the tower,
30 m tall, at half. Its shed, its vine and the dealers' table are invented.

The sixth stretch, on the hills south of the Henares, by OpenStreetMap and photographs on Wikimedia Commons:

| Map | Real place | Where it really is | Leads to |
|---|---|---|---|
| `cerros` | the badlands of Los Cerros, their steep hill of brick-red earth, their survey pillar and the river at their north foot | south-east of Alcalá, across the river | `villalbilla` (south) |
| `villalbilla` | the church, one plain gable front of pale stone with a single door and a belfry set back to its left; the wash-house, one slope of tiles beside a stone fountain. The town hall stands east of the church (a plain house in the game), and a lower street of houses runs south of the old one: the game's arrangement | south of the hills | `carcavas` (east), `los_hueros` (west) |
| `los_hueros` | the second village of the same town, 5 km from it by road and nearer Alcalá than the first: rows of terraced houses, a small church, a park with swings and a fountain before the cultural centre (OpenStreetMap has the centre with its fountain, a park and a place of worship; none drawn after a photograph: the church, brick with a wall of two bells, is the game's own). It hangs west of the village as a dead end; in life it lies north-west | west of Villalbilla | `villalbilla` (east) |
| `carcavas` | the Peña Bermeja, a round hill of red earth with a foot of white gypsum and two pines; banks three tiles high cut through beds of cream, ochre, red and grey clay, with a colony of bee-eaters in one; and the great gully, among broom and rows of olives. The great gully is no one gully of the place, and where the hill stands on the map is the game's | between the two villages | `lossantos` (north) |
| `lossantos` | the church on the highest point, the old school that is now the culture house, the railing over the valley and the masts | on the edge of the plateau, 900 m high | `ermita` (north) |
| `ermita` | the hermitage of brick and rubble with its lantern, among holm oaks | below the village, by the bridge over the Henares | `galiana` (north, over the bridge) |

`yeseria`, the plasterer's workshop, is invented. In a photograph of the village the tower stands to the left of
the nave: the map keeps that side.

The seventh stretch, south-east to north-west, by OpenStreetMap, the IGN's base map and its aerial photographs:

| Map | Real place | Where it really is | Leads to |
|---|---|---|---|
| `galiana` | Camino de los Santos, the farm road from Los Santos de la Humosa; the A-2 at its north end. The Cañada Real Galiana, which gives the map its id, runs on the far side of the town and is signposted there | between the Henares and the railway | `apeadero` |
| `apeadero` | Meco's station: two platforms, its roundabout and the warehouses, all north-west of the tracks. The hut and the stall are invented | 3 km south-east of the town | `llanos` |
| `llanos` | the station road (M-116) under the R-2, the field called El Mar at its east end. The lagoon of El Listón is really south-west of the town | the open plain | `meco` |
| `meco` | the church of the Asunción, of brick with stone corners and a tall tower with a slate spire, seen whole against the wheat north of the town, with the Plaza de la Constitución at the foot of its tower, the silos to the east, the wash house and the pelota wall to the south-west, and a street of terraced houses along the south, the side where most of the town's estates lie. The chalet, the café, the guard post and the padel courts' place are invented | the town | `tractores`, once the Lillostela is won |

The road east of Meco, open after the Lillostela, by OpenStreetMap, Wikipedia and photographs on Wikimedia Commons:

| Map | Real place | Where it really is | Leads to |
|---|---|---|---|
| `tractores` | the dirt farm tracks between Meco and Villanueva de la Torre, east of the Arroyo de las Monjas, across the line between the two regions; beyond the stream, the tarmac lane between the two towns with its red bike lane. The hump and the car are invented | north-north-east of Meco, never across the toll motorway | `meco`, `villanueva` |
| `villanueva` | Villanueva de la Torre: the church of brick, river cobbles and golden stone with its tall tower at the west end and a porch of five arches, the town hall just south-south-west of it across the square, streets of terraced houses, and the roundabout with a copy of the Winged Victory east-south-east of the town hall, where the avenue to Alovera leaves north and then east (the way out is on the east rim) and the road to Azuqueca goes on east. The statue's real look was not seen: it is drawn after the ancient one. The chalet and its colours are invented; distances are not to scale | 4 km north-north-east of Meco | `tractores`, `alovera`, `azuqueca` |
| `alovera` | Alovera: the brick church of San Miguel with its slate-capped tower, a stork's nest and its arcade on the north side of the Plaza Mayor, the town hall facing it from the south across the open square, the obelisk fountain with its two curved walls and stone balls between the two; the road from the west passes under the toll motorway and then over the Henares canal. The town hall is drawn after one photograph: red brick, a wide arched entrance, a clock over the roof. A beach has been announced for the town for years; its plot was not located (probably south of the old town), and its works beside the lane to Azuqueca, its name and the combine (now pushed off the lane) are invented. The canal is really a kilometre from the square. Flats on the lots that were grass: three blocks east of the square, one north-west of the church and a house north of it, and a white warehouse in the wheat south of the works (the town's edge is warehouses in life); none after a photograph | 4.7 km east-north-east of Villanueva | `villanueva`, `azuqueca` |
| `azuqueca` | Azuqueca de Henares: San Miguel (brick tower with rubble panels and a stork, a porch of five arches, the old palm before it) on its square, the town hall south-west of it (red brick, long white balcony, a curved white gable under a clock lantern), Santa Teresa on the west side (honey stone, a belfry wall and no tower; moved stone by stone from a village sixty kilometres away because of a reservoir) with the stone ball of its roundabout, the hermitage of La Soledad in its park beside the lane from Alovera, the three pencils of the park south of the town hall, the bandstand of La Quebradilla, the station on the town's side of the railway and the glassworks with four chimneys (two banded red and white) beyond it, with no name on it. Distances are squeezed, as everywhere. Invented: the float of the parade that shuts the road to Guadalajara (the parade of floats is real), the look and the place of the footbridge over the railway (the town has footbridges and road bridges over the line and no level crossing; this one stands beside the station), the shop and the vet. The Parque del Norte, with its wooden play ship on sand, is at the town's north edge, north and a little west of San Miguel; here it lies just above the town hall. "They say" is kept for the origin of the name and for the inn that was to follow the church. The wake in the wheat south-west is the story's. Twin houses north of the church and by the station and a house west of the town hall, on lots that were grass; existing pictures. |
| `carrizal` | The bird ponds south of Azuqueca, by the Henares: four ponds that were the settling basins of the treatment plant, two large to the north and two smaller to the south, with straight banks and round islets, the plant's round tanks fenced on the west and the river down the east and round the south. The four names are on one sign; which pond is which was not verified. The hide is the game's generic one, the nest on the river path and the logbook are invented. Ten hectares, six of water, and more than two hundred kinds of bird are the reserve's own figures. |
| `puente_arabe` | Guadalajara, the bridge: the old bridge over the Henares (pale brown ashlar, large round arches of unequal width between heavy rounded piers under a cornice on small brackets, a small horseshoe opening in the pier beside the town end's middling arch, the rubble wall and a stone pillar at the town end, a solid abutment at the other, a deck of plain grey slabs between two kerbs), the river a clear green between its banks and half covered by islands of rushes, with willows on its banks; on the far bank the station, wide and low, two floors, salmon wings with small balconies each side of a flat grey-white centre bay with a glass entrance, a low roof of dark brown tile, and before it a mast of two red posts joined at the top; downstream on the town bank the municipal zoo: bare earth, fallen logs, thin-trunked pines, rails of logs, a rubble hut, spotted fallow deer most of them lying down, and mouflons. The river comes from the north and leaves south-west; the real bridge runs north-west to south-east and is walked here west to east. The town is uphill to the south-east, and the road to it climbs a line of steps. From one source only and so drawn but not said in any text: the smaller arch at the station end. Invented: the buffer stop (the real line goes on; the game's ends here), the hospital's look, the houses, the wooded hill, where the paddocks stand. The old road to Azuqueca leaves along the far bank; in the game it lets nobody out. The path to the ponds along the river is the game's. |
| `guadalajara` | Guadalajara, the north of the old town on its hill, entered at its north edge. It is paved and climbs to the south by lines of grey steps; behind the fronts lie tiled roofs; grass is kept to the two ravines and the castle's bank, and tall grass to the ravines. Top left the palace of the diamond points with its front to the south (smooth pale golden ashlar under straight staggered rows of points, the door left of centre between two columns under a garland held by two wild men, a skyline gallery of rounded balconies between twin windows, a wing of the same stone and height with small balconies at the left), the bronze cardinal with his very wide hat, staff with a double cross and open book on a pale block, a flat fountain, and east of them the castle's ruins: long broken walls of rubble and a stout round tower on their bank. Below the palace the town hall (white, square pillars under flat lintels, a white balustrade, a low curved gable, the clock tower at the left end ending in an iron frame with a bell) on the Plaza Mayor, five rows deep, whose north side is a narrow white house with a glazed gallery, a yellow front and a long salmon-orange one, white surrounds and shutters, small black balconies, dark eaves, over an arcade of stone columns. East of the square, on their own street, the church of Santiago (one long wall of brick with boxes of rubble, a cornice on brackets, a doorway of pale stone with a figure in a niche over it) and beside it the palace that is a school (two floors of brick under a gallery of small arches, a plain stone doorway under a pediment). South of the square the market (brick, a stepped gable, a base of rubble, small arched windows), the first rows of sober town houses with glazed balconies along the main street, beige and grey with brick-red bands, and west of it the square of the library's palace (worn ochre plaster with stone at the corners, iron balconies, a wide round doorway of pale stone between columns, set to the left). East: the tower of the wall, broad and plain, and beside it, where the street crosses the north-east ravine, the little bridge of one brick-ringed arch seen from the sunken garden below it, with the stream in its channel (its tale told as "they say"); what is left of a church (a round drum of dull pink-brown brick with three rows of blind arches under a flat rim, before a plain pale building taller than it), a brick palace with iron cages on its windows and a stone doorway, and, on its own little square just west of the tower of the wall (some 110 m from it in life), the brick church with a low lean-to porch on a row of thin columns, dark under it, the nave's low gable set back above and a tower far taller than both under a slate needle. The west ravine is five tiles wide the whole length of the map, below a wall of rubble with two flights of steps down; the five-sided tower stands across it, broad and blunt, of pale cut stone, with a small stone box near its top and a lattice over its door. Compressed: the real town is far longer north to south. Turned to face south so their fronts are seen: the town hall, Santiago, the library's palace. Invented: every roof behind a front, where the lines of steps fall, the stage of a rehearsal beside the street that leaves for the countryside, and that the way asks for the tale of the courtyard to have been heard (the town does act a play in the open from square to square; the old road to Hita did leave by the little bridge), the awnings and shop fronts, the shop and the vet under the arcade, where the apse, the brick palace and the five-sided tower stand, the narrow white house of the square. Not checked against a photograph of its front, and drawn from the notes alone: the palace that is a school. Not claimed: any date, any name on a monument but the brick palace's, Santiago's and the library square's own. |
| `calle_mayor` | Guadalajara, the main street and the south: the street goes on between rows of town houses with glazed balconies, grey, cream, rose and pale blue; west of it the church of El Carmen on its small square (brick under a pediment with a round window, a porch of three stone arches, the plain wall of the convent beside it); east of it the little garden where a white sea god raises an arm in a square green pool among clipped hedges, with the church of San Nicolás on its east side (a tall front of brick under a gable of two curved tiers with a ball at each shoulder and a cross, lower wings whose tops curve up to it with a pale curved hood high on each, a white stone doorway with a figure in a niche) and what is left of a gate (a deep block of rubble and brick with one tall arch). The street ends in the square of the south, five rows deep, with the fountain of one dark column under a wide shallow dish, and south of it the flat-topped church with two buttresses that stand forward under open belfries, one great arch deep in shade and a round window over it, two cypresses and two clipped trees before it. East of the square the park with the white eight-sided bandstand and a cream basin with a ring of small jets inside an iron fence, and the way out to San Roque. Nothing wild lives here. Turned to face south: the church of the south square, El Carmen, San Nicolás. Invented: every roof behind a front, the house rows' colours, where the gate stands. Not checked against a photograph: El Carmen, drawn as a plain church of its order. Not claimed: any date, any name on a monument but the little garden's, the two churches' and the south square's own. |
| `patio_leones` | The palace courtyard, a room longer than it is wide: at the far end a lower gallery of five arches on plain round columns before a deep red wall that stands back in the gallery's shade with grilled windows, a pair of great lions facing each other carved over each of its broken, lobed arches; an upper gallery on twisted columns under griffins; a pierced parapet of stone between the two; a floor of small cobbles crossed by strips of slabs; and down each long side eight columns that stand in the room, for the seven arches of the side galleries, with a paved walk in the shade behind them. The carving of the side galleries is not seen: only their columns. A storyteller sits in it; the town does tell stories here for forty-six hours every June. |
| `sanroque` | Guadalajara, the promenade of San Roque and the pantheon: cream stone on a grey platform with steps, seven tiles wide, a broad centre face with one tall arch and a rose window, a lower arm each side, corner turrets, a drum of long windows as wide as the centre, a ribbed dome of dull purple with a stone crown and a cross, four cypresses, inside a garden walled in even courses of pale stone under a flat cap. Seen from outside only; nothing is said of who it was built for. North of the promenade the park of poplars with the playground of little block castles (blue and green walls, red pitched roofs, arches) on its sand, pools and the hermitage. A dead end. Invented: the hermitage's look (an existing picture stands in; no photograph of the real one was seen, and no text describes it), the houses, where the pools and the playground lie, the wall's look, the find. The real grounds have a school and a convent beside them, drawn here as plain houses. |
| `campina` | The road from Guadalajara to Hita (CM-1003), 21 km of it in one map, south at the bottom: rolling cereal on red clay that nobody walks into. Low down, Tórtola de Henares as one corner: its church on a rise between two pines (a block of pale rubble over a brick base, a white bell-gable with two round openings, a third above and a small clock, after a photograph) and the bronze of an esparto plaiter in its square (after a photograph: the figure sits; the game's is a small seated bronze on a block). Three fingerposts in their true order going north: Ciruelas and Cañizar to the east, Heras de Ayuso to the west. In the upper half the Badiel, flowing east to west between poplars and reeds, under the road's one bridge (the road's lowest point), with the monastery of Sopetrán west of the road on the far bank (a long wing of grey stone in two floors of small windows with its left end roofless, and a square tower with a low tiled roof at its right end, after two photographs; seen from outside). Beyond the top of the map, as one picture: the Muela of Alarilla on the left (a table hill with a pale cap and banded scarps, after a photograph) with a paraglider over it, a small pointed hill beside it, and on the right the cone of Hita, taller, with the village and one tower on its near flank (after photographs). The Muela is drawn lower than the cone, as it is by 21 m. Plain, with nothing of their look said: the few houses that stand for Torre del Burgo (one distant photograph, in which no building can be told apart), the houses of Tórtola, the bridge (no photograph was found: a grey deck between two low stone parapets). Left out: the hermitage of Sopetrán (which bank it stands on was not verified), the packing plant, Taracena and the motorway junction. Invented: the mastiff, the people, the finds, the straw bales across the west end of the monastery's lane, where the tall grass lies, the wake in the wheat, the swell seen once in it and the wake that rests by the bridge once the Jousts are won (see "The Frying Pan Jousts"). No bustard and no reserve: the sources do not show them for this road. Leads to `guadalajara` (west edge) and `hita` (north edge) |
| `hita` | Hita, on the south-west flank of its cone, north at the top, laid out by OpenStreetMap in metres from the Plaza del Arcipreste. Beyond the top of the map, as one picture, the hill close: olive scrub on ochre earth scored by gullies, a broken belt of red clay, a flat crown of pale rock and the white survey pillar on it (after three photographs; the summit is north-east of the square and is drawn there). Under it a slope of tall grass, the cut bank of red clay with three cave doors, a lane of plain houses, and the upper square: the town hall north-west (two floors of ochre render, three iron balconies, a small brick turret on the roof with a clock and a bell in an iron frame, after a photograph; the year on the real dial is told by the sign and not drawn), the house of the book north-east (two floors of red brick banded in pale stone, a wooden eave on brackets, barred windows, after a photograph; its banner is blank and its cloths plain), the roofless church of San Pedro east of it (low ragged rubble walls coursed with brick, a round window, one great round brick arch with the sky through it, after a photograph) and San Juan further east (a square stone tower at its left end with a belfry and a low tiled cap, the nave to its right under tiles, after one photograph taken at dusk: its colours by day and its doorway are deduced). A chest-high rubble parapet with steps holds the upper square over the lower one, which slopes to the gate, with one tree, a small fountain (the game's usual one) and, at its east end, the arcaded house (cream upper floor on a dark beam over two stone columns, as the photograph shows two). The gate of the wall at the square's south-west corner (honey stone, one pointed arch, a blank shield, a gallery on brackets between two round turrets hung on ringed cones, merlons with pointed caps, after two photographs), walked through; outside it the trough and, further down the slope west of the ramp, the pillory (a plain stone column on three steps, after a photograph). The wall runs down the west side and along the south, and under its south stretch lie the lists (a ring of sand inside an oxblood barrier with black posts, stone steps on the north side only against the wall, a small arch at the head of their stair, after a photograph; a white warrior in a pointed helmet with a wooden lance on a brick plinth at the entrance, from a description). The road (GU-150) climbs outside the west wall and goes on north to Espinosa de Henares with no way out; the post to Padilla stands on the low road. Plain, with nothing of their look said by any sign: the cave doors (one photograph of one door, in a bank of red clay with pale rubble round a brick arch; where the real ones stand was not found), the houses of the lane, the shop and the vet. Invented: the pennants along the wall, the quintain, the tilt down the middle of the sand, everything held in the lists (see "The Frying Pan Jousts"), the fisherman's joke at the trough, who stands where, where the lamps stand, the find, the tall grass. The third cave door is walked into (`bodego`). Left out: the castle (only low stumps are left), every restaurant and wine cellar, the gate's arms, the niche with the seated figure, the car park. Leads to `campina` (south edge), `casa_museo` and `bodego` |
| `bodego` | One of Hita's cave houses, one invented room of plain stone in two parts: the entrance and, past a doorway, the back room, dark until a technique lights it, with a find. No photograph of an inside was found, nothing of its look is said, and it is a place for keeping things cool: no cask, no jar, no wine. Leads only back to `hita` |
| `casa_museo` | The house of the book, one invented room: a reading stand with the book open at its last page, which is read as a sign, a cabinet with the fable of the mouse of Guadalajara (the book's own, told short), and a guide. The last page is told after the book's battle of the kitchen, in the game's words: the two armies, pots for helmets and pans for shields, the leek that strikes first, the prawns of the Henares and the whale that ends it with a hug; the line in pencil under it is invented. Nothing of the inside of the real house is drawn |

The eighth stretch, down the Jarama and then west, by the region's green-route guides, OpenStreetMap and photographs on Wikimedia Commons:

| Map | Real place | Where it really is | Leads to |
|---|---|---|---|
| `riosur` | the Jarama below Mejorada: the convent of the Cristo de Rivas on its cliff, on the west bank; the fields of El Piul; the green lattice railway bridge of La Poveda | between Mejorada and the lagoon, north to south | `rivas`, `velilla` (east bank, by boat) |
| `velilla` | Laguna El Raso with its reeds and a white rock on its shore, and the town's square with a church of cream plaster and a porch on red posts (which of the town's churches it is was not checked). The ochre town hall with its clock tower stands south-east of the square, smaller than it is. On the square, slabs of rusted steel lean over a low basin among pale lamp columns, both drawn after photographs. East of the old town a small square with a playground and the library, and south of it a street with the auditorium and its fountain, terraced houses and villas: OpenStreetMap has the library and the auditorium with its fountain north-east of the square and a square of that name south-east; the game's arrangement, and neither building is drawn after a photograph. The hide and the house beside it are made up | on the east bank, half way between Mejorada and the railway bridge | `riosur` (west) |
| `rivas` | the lagoon of El Campillo, a flooded gravel pit: the old town with its brick church to the north-west, the cliffs and the steam railway to the north, the visitors' centre with its straight-tusked elephants to the south; the Jarama south of that under the old iron road bridge, whose colour is a guess. A lane of one tile climbs between the church and the shop to the town; that a footpath joins the two is not verified | south-east of the town of today | `cantiles` (west), `rivas_centro` (up the lane) |
| `rivas_centro` | the town on the plateau, a branch off the road: the town hall (a block faced in terracotta with two bands of slats, on thin columns over green glass, after photographs), the square east of it with a fountain (the game's usual one; the map marks a fountain there), the house of culture with the library (pale pillars and glass under a band of stone, a brick floor behind, after one photograph taken at night: its colours by day are deduced), the auditorium (a tall blind block of pale panels with an iron stair outside and rust-red wings, after photographs; it carries a person's name and is called "the auditorium"), and the blue shed of the covered pool at the sports centre (after a photograph). Plain, with nothing of their look said: the flats, the terraced houses, Parque de Montarco, Parque del Encuentro and Parque de Bellavista, which stands 1.7 km east of the town hall and is drawn on the east edge. The steps down to the lagoon are not verified. Left out by rule: the underground stations, the shopping centre and the park that carries its name, the second auditorium, the trenches | north-west of the lagoon; places from OpenStreetMap, in metres from the town hall | `covibar` (north), `rivas` (down the steps) |
| `covibar` | the estate north of the centre, a dead end: the parish of Santa Mónica (all rusted steel, a long low body rising to a pointed prow over a heap of boxes each with a pale window, after photographs), the long park with its row of six fountains (the map marks six; they are the game's jets) and the steel lookout (a round tower with a winding stair in a drum of mesh and a wide flat ring on top, after a photograph; the map marks it disused, so nobody climbs it), Parque de Asturias (big cedars over sand, swings, after a photograph). Plain, with nothing of their look said: the flats, the estate's hall, the pools, the kiosk and the square, one of the many the map names after regions | north of the town hall, the church east of the park as on the map | `rivas_centro` (south) |
| `cantiles` | Los Cortados, the gypsum cliffs over the Manzanares, with the survey pillar and the log rail of their path. A continuous path on to Vallecas is not verified | west of the old town | `valdecarros` (west) |
| `observatorio` | invented hide on stilts; the real ones by the water are low | the south shore | |

The ninth stretch, east to west, by OpenStreetMap, the IGN's base map and photographs:

| Map | Real place | Where it really is | Leads to |
|---|---|---|---|
| `valdecarros` | Ensanche de Vallecas and Valdecarros: a grid of new streets, plots without houses yet, a crane over a block still in concrete. The hut, the billboard and the brush are invented | 3.3 km south-east of the old village, the last of the city before the cliffs of Rivas | `villa` (west), `almodovar` (north) |
| `villa` | Paseo de Federico García Lorca and the church of San Pedro Ad Víncula, stone and brick with a slate spire; the air tree of the Ensanche's boulevard brought beside the square. The mural is our own drawing | the old village, with its station north-west of the church and the line north of both. The air tree is really south-west of it | `albufera` (west) |
| `albufera` | Avenida de la Albufera with the bridge of the M-30 across its west end and the back of a football ground's stand, with nothing written on it | between the two old parts of Vallecas | `tiopio` (north), `palomeras` (south), `lago` (the stairs) |
| `palomeras` | the brick estates of Palomeras with their tall arches, and a pond as in its park. The water fight has no name or date | south of the avenue; the park is also south | `albufera` |
| `tiopio` | Parque del Cerro del Tío Pío: seven grass hills and the terrace over the city. From it Madrid lies to the west; the map looks north to it | north of the avenue | `albufera` |

The skyline is an arrangement of the city's tall outlines, not a survey of what is seen from the railing.

The way on foot from Coslada to Vallecas, by the same sources and the city's walk of the district's heritage. Its
two outer ends open with the ninth stamp and are marked `late` in `game/maps.gd`, so that a game from before places
were kept is not told it came that way:

| Map | Real place | Where it really is | Leads to |
|---|---|---|---|
| `ambroz` | Lagunas de Ambroz: groundwater in the open pits of a clay mine that closed in 2007, under its stepped orange faces, with the pylons on the skyline. The hopper, the digger and the jetty are invented | west of Coslada, north-east of the old village | `humedal` (east), `vicalvaro` (west) |
| `vicalvaro` | the old village: Santa María la Antigua, brick and rubble with its square tower; the long brick range that was a cloth mill, a barracks and is a university today, unnamed in the game, with a sandy pitch before it. The square in front of the church is larger than the real one | annexed to Madrid in 1951; its halt is south of the village, on the line to Coslada | `ambroz` (east), `almodovar` (south, over the track) |
| `almodovar` | Cerro Almodóvar: a wide bare table hill of ochre earth in level terraces, 726 m, with an aerial mast, the survey pillar and a worn track up its side; giant tortoises were found in the clay by its foot. Its flat top is a map's width here, and the view puts Vicálvaro in front and Madrid to its left | between Vicálvaro and the plots of Valdecarros | `vicalvaro` (north), `valdecarros` (south) |

The last stretch, by OpenStreetMap, the city's own pages and photographs on Wikimedia Commons:

| Map | Real place | Where it really is | Leads to |
|---|---|---|---|
| `lago` | the lake of the Casa de Campo: its jet, the row of boats and the boathouse on the south bank, the information hut on the east one, stone pines; the halt south of it all. The service train that stops there is invented, and so is the picnic in the reeds | west of the centre; the game puts it a train ride from Vallecas | `albufera` (the train), `feria` (west) |
| `feria`, `bruja`, `rusa`, `noria` | an invented fair, shut for the night: a painted gate, bumper cars, a duck pond, a strength tester and lanterns along the avenue, with the wheel and the coaster over its trees. No ride, name or layout of the real amusement park | nowhere | each other, `lago`, `sol` by a cable car on no map |
| `sol` | Puerta del Sol **looking south**, because only fronts that look down the screen can be drawn: the clock building at the top, the king on his horse and the white statue to its right (west), the glass dome to its left (east), cream terraces round it all and nine streets, all fenced off: one at each side of the clock building, two to the east, two to the west and three behind the player | the centre. The pit, the cable car and the counter are invented | `noria` (the cable car), `sala_1` (the Casa de los Sellos) |

The Casa de los Sellos keeps the outline of the building with the clock and nothing else of it: no name, no flag,
no coat of arms, a rubber stamp in the gable. The square leaves out the bear, the neon sign and any mark of the
underground. `LillomonTown.SQUARES` is what carries its paving and its houses on past the edge.

## What is seen on the road before the lists

Traces of what moves the wheat and the children on their way to Hita, all in places that were already
there. A trace is a piece of `over` with a `floor` (laid on the ground, walked over), a sign, or a
`sightings` entry. One tile changed for it: the post of `sign_hueco_arena` in `alovera`, grass before;
a game kept on it wakes beside it.

| Map | The child (`from` `league_champion`) | Gone with | The trace |
|---|---|---|---|
| `meco` | `arturo_trigo`, at the east end, his back to the player | `seen_villanueva` | the guard's last line of `guardia_paso`, said only with the Lillostela |
| `tractores` | `gabriel_resalto`, below the hump | `jousts_open` | `surco_camino`, a furrow across the track; the second pen line of `sign_resalto` |
| `villanueva` | `bruno_rotonda`, by the roundabout | `jousts_open` | the report in `jubilado_villanueva`; the last sentences of `sign_victoria` |
| `alovera` | `emma_playa`, at the fence of the works | `jousts_open` | `hueco_arena` on the sand and `sign_hueco_arena`, a post outside the north fence; the second line of `exploradora_alovera_after_2` |
| `carrizal` | `amaya_observatorio`, by the logbook | `jousts_open` | the sighting `lomo_carrizal` (picture `lomo_carrizo`), in the river's reeds by the north way out, where nobody passes without coming near |
| `guadalajara` | `ruben_palacio` before the palace, `adela_puente` on the little bridge | `jousts_open` | |
| `campina` | `arturo_badiel` | `jousts_open` | the sighting `estela_badiel` |

- **The children** are second entries of the same actor with no `team`: they are not in
  `LillomonMaps.trainers()` nor in `graded()`, and the entry at home is untouched. Their creatures are
  only in their words.
- **Both sightings carry `until: whale_joined`**: `_glimpse` reads it with `LillomonMaps.present`, so a
  game the whale has joined is shown neither. Everything else stays for good: each tells of something
  that happened.
- **The pictures** are drawn by `tools/generate_villanueva.py surco_camino hueco_arena` and
  `tools/generate_azuqueca.py lomo_carrizo`.
- **To look at them**: `scripts/engine-shot.sh ... -- --league=1 --at=<map>,<x>,<y>`; add
  `--flags=seen_villanueva` to see Meco without Arturo, `--flags=jousts_open` to see the road without
  the children, and `--glimpse=1` at `carrizal,23,2` for the back over the reeds.

## The Frying Pan Jousts

What is played in the lists of `hita` after the ending. The rules are data in `game/jousts.gd`
(`LillomonJousts`), the play in `story/jousts.gd`, the board, the riders and the Rural Lillostela in
`view/screens.gd`.

- **Who may enter**: a game with the Lillostela (`league_champion`), the last page of the book read in
  `casa_museo` (`read_libro_hita`, set by reading it) and four creatures in the team. The keeper says
  which is missing. The first time she opens the lists (`jousts_open`) the knights and the judge
  stand on the sand; they are `justa_<id>` and `juez_justas` in the map, with no team, grade or
  stamp, so they are in no count of trainers.
- **A bout**: two of the player's creatures ride, three against whoever closes the lists. The bag
  is shut and everybody is healed before and after. Whoever rode rests the next bout
  (`LillomonMonster.rode`), unless too few would be left; leaving Hita ends the sitting and clears it.
  The knight's team is `KNIGHTS[n].team`, lifted so its strongest stands one level under the
  player's best, each with the techniques written for it.
- **What it gives**: the first win over a knight ties their ribbon (`ribbon_<id>`) and pays `PRIZE`
  coins; a loss takes nothing. A beaten knight gives one bout a day (`joust_day_<id>`) for no coins
  and a share of the experience that leaves a day of every knight worth one daily rematch
  (`teaches`). A knight is added by a row in `KNIGHTS`: the board, the Rural Lillostela's grid and
  the pass read the list, and no text says how many there are.
- **The ending**: the last knight beaten sets `jousts_won`; the whale's scene follows at once and
  sets `jousts_hugged`, and a game that has the first without the second sees it from the keeper.
  Then the Rural Lillostela (`assets/ui/lillostela_rural.png`, by `tools/generate_marks.py`).
- **The whale**: from `jousts_won` until `whale_joined` a wake rests on `campina`
  (`WAKE_AT`). Standing still beside it for `WAKE_WAIT` seconds brings Ballenares at the Wayfarers'
  level, with their rules; it is not one of them and holds no way stamp.

`playthrough.gd -- justas 40` is its balance (`-- justas 40 arturo` measures one knight alone): a team with one at 50 and four at 48, every group
that can ride. On normal the thinking bot wins, of 100 bouts over every pair, 56 against Gabriel, 74
Bruno, 92 Emma, 92 Adela, 67 Amaya, 55 Rubén and 62 against Arturo with three (69 with the team led by water, 36 by rock, 80 by lightning; the bot that only hits wins 42, 12 and 44, a mean of 33 against 62 for whoever thinks). No two knights ride the same creature. Its best pair wins
88 or more against everybody but Arturo with the team led by rock (75). A knight under 55 or well over
90 there has its levels moved; the two gentlest are left a little over it. A bout lost teaches the team about 750 experience and a wild fight
on the road about 1,100, so losing to an unbeaten knight on purpose is no way to train; a sitting
teaches 11,000 to 16,000 and a day of the beaten list about 3,400.

Invented, all of it: the Jousts, their keeper, the knights' titles and devices, the judge, the pot
that is lent, the ribbons, the Rural Lillostela and the whale. No real festival is named or drawn,
and the book's last page is told in the game's own words.

## The rag rabbit and its king

`dudu` and `dudurrey` are written in `SPECIES` after everybody older, so nobody's place in that list moves, and
`LillomonBestiary.LAST_PAGES` puts their pages after the legendaries': 135 and 136. The line is in no
grass, no team of the road, no `brings` or `offers` and no dealer's stock. Dudú grows at 32 as the
other handed-over lines of two do. Dudurrey's own technique is `capaestelar`: a hit of light with
`sip` and `cleanse` together, which no other technique has.

`patty` and `pattyreina` are written after them all and close `LAST_PAGES`: pages 146 and 147. The
line is in one child's teams only (her first four, the six she comes back with, her squire at the
Jousts) and she hands the first form over through `LillomonGang.STARS`, at the level `STAR_FIRST`
gives it, under the 36 it grows at, the level the hare of the fields takes its last form, so her team is
in its last form at the same stamps as before. Pattyreina's own technique is `trebolada`.

How one is had, all of it in `LillomonJousts` (`LOST…`) and `story/jousts.gd`:

- **Arturo's word**: with `ribbon_arturo` held, `justa_arturo` tells of the brother
  (`justa_arturo_dudu`, which sets `dudu_told`): right after the bout that ties the ribbon, or the
  first time he is spoken to in a game that already holds it. Then `…_dudu_again` until it is found
  and `…_dudu_found` once (`dudu_thanked`).
- **The mark**: while `LillomonJousts.sought` (ribbon, `dudu_told`, no `dudu_joined`) the picture
  `nudos_trapo` (`tools/generate_hita.py`) stands on `LOST_AT`, a wheat tile of `campina`. No tile of
  the map changes for it. Standing still beside it for `LOST_WAIT` seconds brings a Dudú at
  `LOST_LEVEL` with no fight; `dudu_joined` is set and stored before anything is said.
- **The goal** has a line of its own, `dudu_goal`, while it is sought.
- **Arturo's last bout** opens with a Dudurrey at 52 (`capaestelar`, `embestida`, `clarear`) before
  his Espadañón and his Carlancón; his fights in Meco have teams of their own.

Invented, both of them, and their names.

## Controller

A controller or a keyboard plays the whole game (`view/keys.gd`, wired in `main.gd`): directions
walk and move the focus, A talks and presses, B goes back, Start, X or Y opens the team. On the
emulator: `adb shell input keyevent DPAD_DOWN`, `BUTTON_A`, `BUTTON_B`, `BUTTON_START`.

## Saved games

`game/save.gd` writes `LillomonSave.VERSION`. A map whose tiles move gets a row in `GROWN` and a new version, so a
game kept on it wakes on the same spot. Older saves load: a missing difficulty is normal, an item's
former name is mapped (`LillomonItems.FORMER`), and a creature with no chosen techniques uses its
usual ones. `test_a_saved_game_of_the_last_beta_still_loads` pins it.

What a creature knows is never saved: it is worked out from its level, from the list written for
its species and from the common techniques of its elements (`LillomonTechniques.BY_ELEMENT`). So a
technique added to either is known at once by every saved creature past its level, with no new
save version. A game is told of that once on loading (the flag `told_techniques`); a technique
added later joins `LillomonTechniques.TOLD_ON_LOADING` and the flag gets a new name, or old games
hear nothing. A new creature takes the common ones of its elements with nothing written for it.
Never rename or remove a technique's id: saved choices hold it.

## Slim engine

`engine-profile.py` leaves out of Godot what the game does not use (Summandos' set): the arm64
APK is 22 MB (beta 0.14.2) where the full engine gave 30 at beta 0.9.7. `scripts/engine-template.sh engine/lillomon` builds the template
(`export/template-release.apk`, git-ignored) when the profile or Godot's version changes, and
`scripts/engine-export.sh` uses it by itself. Run the smoke test after any rebuild: what the
profile removes only fails on the phone.
