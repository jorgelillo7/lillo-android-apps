# Design — El Gran Llorón

**Decided by the owner:** against the computer (pass-and-play is at most a later change); a
knockout of eight managers drawn from the seed; the player is the eighth; the reporter is in
and does not play; a Godot game in `engine/`, the repo's second, on `lillo_core`; the setting is
a medieval tournament arena with one-on-one duels seen from above; fun comes first; a new icon;
the private deck is retired and a short selection of it goes public.

**Decided here, for the owner to review:** an XI with three stars, the fichaje estelar once a
tournament, two hearts a duel (§§ 3–5).

Everything else is a recommendation, with what it costs.

## 1. Where it lives and the Play app

| Option | For | Against |
|---|---|---|
| **A. Same Play app: `engine/league-cards/`, package `com.jorgelillo.leaguecards`** (recommended) | Today's players get 2.0 as an update; installs, ratings and reviews stay; the privacy page `/privacy/league-cards/`, the Release workflow's `app` choice and `play-status` keep their id | A Godot bundle must replace a Compose one under the same upload key (§ 11 lists what to check) |
| B. A new Play app (`com.jorgelillo.granlloron`) | A clean start, like Summandos | Today's players are left on 1.8; a new listing, privacy page and first review; two apps to keep or one to unpublish |

Recommended **A**. The folder keeps the id `league-cards`; the store title may change to
"El Gran Llorón" (owner's call at release time, a listing change only).

The game follows `engine/README.md`'s layout, as Summandos does:

```
engine/league-cards/
  game/      bracket, market, tocs, arena (the clash simulation), reporter, deck, progress,
             palette, texts; RefCounted, unit tested, no nodes
  view/      arena (3D, top-down), market and hand, chat, bracket, trophies, ui
  main.gd    wires game/ and view/
  assets/    deck/league.json (the public deck), fonts, icons, sounds, art/ (generated)
  play/      the thin Gradle module with the Play listing (namespace com.jorgelillo.leaguecards)
  tools/     generate_icon.py, generate_sounds.py, generate_art.py, balance.gd, smoke_test.sh,
             capture_store_screenshots.sh, generate_store_assets.py
  tests/     GUT, cited by openspec/specs/league-cards/
```

## 2. The tournament: a knockout with a repesca

Eight managers; the bracket is drawn from the tournament's seed.

| Round | Main bracket | Repesca de los Llorones |
|---|---|---|
| 1 | Quarter-finals (4 duels) | — |
| 2 | Semi-finals (2) | The four quarter-final losers (2) |
| 3 | Final (1) | Repesca final (1) |

- **El Gran Llorón** is whoever loses the repesca final: lost in the quarter-finals, then lost
  again with a second chance. It has its own ending and its own place in the final chronicle.
- **Why a repesca:** in a plain knockout there is no single last place (four lose in the first
  round), and a player out after one duel has played about a minute. With the repesca everyone
  plays at least two duels, the quarter-final loser has a reason to keep going (not becoming the
  Gran Llorón), and the joke of the name gets a real loser.
- Endings by result: champion, runner-up, semi-finalist, repesca winner ("el menos llorón de los
  llorones"), out in the repesca semi, el Gran Llorón; plus bankrupt champion and beaten in the
  final by each TOC.
- **Short and full.** The tournament is already short (2–3 duels, ~3–4 minutes), so the short
  mode goes. A rematch ("Otro torneo") is one tap from the end screen, with a new draw.

## 3. The squad: an XI with three stars

| Option | For | Against |
|---|---|---|
| A. Full XI, every player named | Closest to real fantasy | 88 players to balance; the market drowns in small moves |
| B. No squad, one strength number | Simplest | No stars, no clauses: nowhere for a TOC to act; nothing to put in the arena |
| **C. Eight base units and three stars** (decided here) | The XI fills the arena; the market is about three players per team, where every TOC acts | Base units never change |

Base units take the team's base strength. Each star is named, has a value, a release clause and
a **role**, which is its ability in the arena:

| Role | Ability |
|---|---|
| Wall | Absorbs the first hits on its row |
| Striker | A big hit on the first clash |
| Winger | Hits the second row, past the first |
| Keeper | Gets up once after falling |

## 4. The market and the hand

Every manager starts with the same money and earns more after each round for asaltos won. Money
never goes below zero. **All eight keep trading every round**, also those out of the bracket:
the market is the league's, not the bracket's, so every TOC acts every round and a knocked-out
rival can still ruin your final.

Each round the market has three moments, so timing means something:

1. **Early** (Monday): early movers act.
2. **You**: you play one card from a hand of three, or pass.
3. **Late** (Thursday, before the line-ups lock): late movers act, and see your move.

| Card | Effect, as seen in the arena |
|---|---|
| Fichaje | Buy a free star at its value: it walks onto your side |
| Clausulazo | Pay a rival star's clause to its owner, no refusal: it crosses the pitch to your side |
| Blindaje | Raise one of your stars' clause (costs part of the rise): a shield over its head |
| Venta | Sell a star at its value |
| Táctica | Changes your rows for one asalto: pressing (front row hits harder), catenaccio (the wall absorbs more), counter (every unit hits back once) |

A tactic can also be played between asaltos. Stars' values rise or fall each round with how they
did, so buying early pays. **Fichaje estelar**: once a tournament, outside the hand, the best free
star for nothing, with its own entrance.

## 5. The duel in the arena

- **Lines.** Each XI lines up in rows by position: defenders in front, midfielders, forwards, the
  keeper at the back. Each unit has stamina and power from its rating.
- **An asalto.** Both lines advance and clash; units hit the nearest opponent until one side has
  nobody standing. The loser loses a heart.
- **Hearts: two each, best of three asaltos** (decided here). Three would make a duel last up to
  five asaltos, about 40 s, and slow the tournament for little.
- **Determinism.** `game/arena.gd` simulates an asalto into an *event log* (tick, attacker,
  target, damage, fall, ability) from the seed, the round, the asalto and the sides; `view/`
  only replays it. Tests check the log; a saved tournament resumes exactly. The other duels of
  the round are simulated the same way, without drawing.
- **Watching.** Tap to double the speed, a button to skip to the result; with animations off in
  the game's settings, the result shows at once.

## 6. The setting: a tournament of houses, in football's terms

The genre and the mood come from medieval arena duels; nothing is taken from any particular
game (name, art, units or screens). What fills the arena is the league:

- **The managers are lords of their houses.** Each team is a house with a crest and colours
  (from its team name); the XI wears its tabard over the kit.
- **The arena is a pitch** walled in like a tournament ground, seen from above, the stands full
  of the houses' supporters with their banners.
- **The box** holds the trophy, a cup that cries, and the managers already out, who react to the
  clash.
- **The reporter** is the tournament's herald and chronicler, at his desk by the box.
- **At the top**: both houses' names with VS between them and their hearts.
- **Win screen**: the house's banner, the money won and, at the end, the reporter's chronicle.

## 7. Making it fun

Fun is the owner's first priority; these are the rules the screens and the balance follow.

- **Pace.** A round is under a minute: one card, the clash, a line of chat. No screen waits
  without a reason; text never blocks the clash. The whole tournament is 3–4 minutes, made to
  be replayed.
- **Decisions you see.** Every card changes something on the pitch before the clash starts (a
  star walking on or crossing over, a shield, a row moving up). A tactic between asaltos answers
  what just happened.
- **Surprise.** The late movers' buyouts arrive as a banner ("¡Clausulazo!") just before the
  clash, after you have played; the reporter's tip is the warning you may ignore. Market events
  (a "veda de caza" round of buyouts, a recálculo) change a round's rules now and then. A star's
  ability can turn an asalto.
- **Comebacks.** The repesca; a tactic that favours the side with fewer units; the fichaje
  estelar held for the right moment.
- **Something to collect.** Endings, achievements, beating each TOC in the final.

## 8. The rivals' TOCs

Each rival has a `toc` and a base strength. A TOC is a rule for the computer's market turn and
tactics, plus its own chat lines. The **leader**, for the hunter, is the manager whose squad is
worth most at the start of the round (a knockout has no table).

| TOC | Moment | Market rule | Plays differently because |
|---|---|---|---|
| **Farmer** | Early | Buys the free star rising fastest; raises its clauses most rounds, lowers them once the star cools | The only one that buys before a star pays off; hard to buy out |
| **Hunter** | Late | Rarely moves, but buys out the leader's best star when it can pay; shields only its own best star, high | Being worth most makes you its prey |
| **Speculator** | Early | Buys and sells almost every round; now and then one big buyout | Its squad changes every round; never shields, so its stars are cheap to take |
| **Patient** | — | Almost never trades; shields every star | A wall: high clauses, a steady XI |
| **Last-minute** | Late | Buys out the star you just bought or shielded least | Punishes your move of this round |
| **Collector** | Early | Has favourite stars (deck data); buys a favourite whenever it is free or affordable, over its value, and never sells one | Its targets are known; selling a favourite to it pays |
| **Arsonist** | Early | Starts buyouts; after its buyout every other rival is more likely to buy out in that round's late moment | Its move sets off a chain: that round's market goes wild |

## 9. The reporter

He gives a tip before the market (true: which star a late mover is after), one line of
commentary per asalto, the headline and a two- or three-line chronicle that opens each round's
chat (picked by the round's most notable fact: a buyout, an upset, the fichaje estelar, your
elimination), and "La crónica del Gran Llorón" at the end, which the share button shares.
Chronicle templates by situation are deck data and do not repeat within a tournament until their
pool is used up.

## 10. Art, animation and sound

**Figures and animation.**

| Option | Cost | For | Against |
|---|---|---|---|
| **A. `LilloFigure` units in house colours, moved by `LilloFormation` and drawn with `LilloCrowdView`** (recommended) | Low: all in `lillo_core`, as Summandos' crowds | No assets to fetch; builds and tests in CI; 22 units are far below what Summandos already draws | Cartoon figures, few poses |
| B. A free CC0 character kit, baked with `LilloPoseBaker` into a `LilloAnimatedCrowd`; the stars play the full animation | Medium: pin the model in `models.txt`, bake, repaint in house colours | Real walk, hit and fall poses | A download per build; heavier APK |
| C. A bought pack | Medium | — | Never in the repo; the release becomes Mac-only, as Summandos' |

Recommended **A**, with **B** for the stars once A plays well. No bought packs.

**Generated art (Gemini).** For the arena's backdrop and stands, the house crests and the
cards' illustrations, `tools/generate_art.py` calls Gemini's image API directly over REST (no
dependency on another repo), with the prompts versioned in `tools/art_prompts.json`; its PNGs are
committed and regenerated, never edited by hand, as the icons are. The API key is read when the
script runs (from Secret Manager with `gcloud`) and is never written to a file, a commit or a
log. A failed generation keeps the last committed image. Rules for the prompts and the review:

- No likeness of any real person: the managers are their crests and colours, never portraits.
- Nothing that imitates the art, units or characters of an existing game; each image is
  reviewed against that before it is committed.

**Icon.** `tools/generate_icon.py` (Pillow, like Summandos'): a gold tournament cup on a
heraldic shield, one big tear running down the cup, on pitch green. At 48 px it reads as "a cup
that cries"; the monochrome layer is the cup and the tear. Previewed with
`scripts/engine_icon_preview.py` and shown to the owner before it is committed.

**Sound.** `tools/generate_sounds.py` on `engine/core/tools/lillo_sfx.py`: clash, fall, the
buyout banner, the crowd, the win fanfare. Played through `LilloAudio`.

**Look.** Both looks (day and night arena), palette in `game/palette.gd`, checked with
`LilloColours` under colour blindness as Summandos' is.

## 11. Replacing the Compose app on Play

A spike answered whether the Godot game can ship as an update of today's app: **yes**.

| Check | Result |
|---|---|
| Signing | A minimal Godot 4.7.2 build with `lillo_core`, package `com.jorgelillo.leaguecards`, signed with league-cards' upload key: same certificate (SHA-256 `21:3F:3F:F8…38:FE:BA`) |
| Update over 1.8 | `adb install -r` over the 1.8 release build: accepted, versionCode 10 → 11, no uninstall |
| targetSdk | Falls from 37 to 36 (Godot 4.7.2's template). Android accepts the update; Play requires 36 or higher for new apps and updates since 31 August 2026, so 36 is enough |
| minSdk | 24, as today: no device loses the update |
| The 1.x save | Godot's `user://` is the app's `files/`; `files/datastore/league.preferences_pb` is read from GDScript with a small protobuf reader, and the JSON under `"state"` gives the record (seasons played, endings seen, achievements, history) |
| Size | 25 MB APK (arm64) and 25 MB bundle, against 1.7 MB for 1.8; a slim engine (`engine-profile.py`) brings it down |
| Backups | Summandos' preset sets `user_data_backup/allow=false`; league-cards must set it to `true`, as 1.x backs up `files/datastore/` |
| Play Console | Still to see: Play's own checks on upload (the owner uploads a draft to internal testing; never production) |

league-cards becomes an engine game in the Release workflow (upload with
`scripts/engine-release.sh`, promote and listing through the workflow).

## 12. Retiring the private deck

**Decision and why.** The owner retires the private deck: the managers have agreed to appear
under their league nicknames, so a short selection of their lines becomes public content in this
repo (`deck-selection.md`, then `assets/deck/league.json`). There is one deck, in the repo. The
reason goes in `docs/decisions.md` so that a later change does not hide it again as "private".

Kept out even with consent: anything personal or from outside the league (partners, holidays,
barbecues, politics), insults, and real footballers' names.

**What goes, and when.** The 1.x Compose app stays as it is until 2.0 is live on production,
because a 1.9 fix would still need its private-deck build. Then one retirement change removes,
together: `apps/league-cards` and its modules in `settings.gradle.kts`, the `leagueCards.privateDir`
property and its packing in `app/` and `domain/` build files, the Release workflow's private-deck
step and its bundle check, `league-cards` in `scripts/set-release-secrets.sh`, the README's
warning, the forced-sample store captures, the private-deck test, and the `DESIGN.md` rule about
the private deck's long cards. `../lloros-league` and the GitHub secret are deleted only then,
with the owner's confirmation.

**Docs that change with the move.** `docs/decisions.md` (the line saying Compose games stay in
`apps/`, and the new deck decision), `engine/README.md` (the same sentence), `CLAUDE.md` (the
apps list, the two-kinds table, the private deck in Releasing), `openspec/project.md` (the row
moves to the engine games).

## 13. Balance

`tools/balance.gd` plays many tournaments with set strategies:

- A careful player (shields their best star, buys out when ahead on money, answers the tip) wins
  at least one tournament in five (chance alone is one in eight) and is el Gran Llorón in fewer
  than one in twenty.
- A player who always passes wins fewer than one in sixteen.
- With the eighth seat played by the careful strategy, no TOC wins more than a quarter.
- Each TOC's rule shows in the market log over 200 tournaments (§ 8).
- No asalto lasts more than a set number of ticks.
