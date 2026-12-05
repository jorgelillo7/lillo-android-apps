# League Cards 2.0, El Gran Llorón: design

> **Superseded by 3.0** (December 2026): the game is now a penalty shootout with cards and its
> 2.x code has left the repo (history up to the `league-cards/v18` tag). This plan is kept as the
> record of 2.x; the current game is in `engine/league-cards/README.md` and
> `openspec/specs/league-cards/`.

The design agreed and built for 2.0 (formerly `openspec/changes/league-cards-gran-lloron/design.md`;
the behaviour it led to is in `openspec/specs/league-cards/`). Kept as the record of the choices
and the measured balance.

**Decided by the owner:** against the computer (pass-and-play is at most a later change); a
knockout of eight managers drawn from the seed; the player is the eighth; the reporter is in
and does not play; a Godot game in `engine/`, the repo's second, on `lillo_core`; the setting is
a medieval tournament arena with one-on-one duels seen from above; fun comes first; a new icon;
the private deck is retired and a short selection of it goes public.

**Decided after playing the prototype** (owner, through the expert review): everything in the
first playable 2.0 is built in `engine/league-cards/`; fútbol 7 instead of an XI; the final del
llanto; adaptive divisions with no difficulty selector (§§ 2–9, 13). Each seat has a power from its
deck character, good and bad, that holds for whoever sits there (§ 8b); lillogafe's buyouts get
injured for an asalto half the time and fire up the other half. Each team plays in its deck colour (§ 10).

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

## 2. The tournament: a knockout, the repesca and the final del llanto

Eight seats: the seven managers and the guest. The player takes one seat (§ 8a). The bracket is
drawn from the tournament's seed over the seats, so a weekly jornada gives every friend the same
bracket, whoever they are.

| Round | Main bracket | Repesca de los Llorones |
|---|---|---|
| 1 | Quarter-finals (4 duels) | — |
| 2 | Semi-finals (2) | The four quarter-final losers (2): the winners are saved |
| 3 | Final (1) | **Final del llanto**: the two repesca losers; the loser is **el Gran Llorón** |

- **Why the final del llanto.** The first version made the loser of the *winners'* repesca final
  el Gran Llorón. That let the worst player escape the title: a player who loses every duel went
  out in the repesca semi. Now losing twice puts you in the final del llanto, and losing it makes
  you el Gran Llorón. The name always lands on whoever cried most, and the bottom of the
  tournament has its own final.
- **Everyone plays two or three duels** (`test_everyone_plays_two_or_three_duels_and_gets_one_result`).
- **Results:** champion, runner-up, semi-finalist, saved in the repesca, escaped the llanto, el
  Gran Llorón. Each has an ending text.
- A tournament is about six asaltos for the player, 4–5 minutes. "Otro torneo" is one tap.

## 3. The squad: seven-a-side

| Option | For | Against |
|---|---|---|
| A. An XI (the first prototype) | Football's number | A shop buys 2–3 units out of 11, so no single choice changed an asalto: in the balance runs a random buyer won as often as a careful one |
| **B. Fútbol 7: a keeper and six** (decided here) | Each buy is a sixth of the team; the balance shows skill (§ 13); the figures are big enough to read | Fewer bodies on the pitch |

- **Start:** seven canteranos (a keeper, two of each field type), weak and grey.
- **Types** form a triangle: defender › forward › winger › defender. A type deals 1.5× to the one
  it beats and takes 1/1.5 from it.
  - The keeper stands behind and gets up once.
  - Melee units hit the nearest row standing.
  - Wingers shoot past the front at defenders.
  - A forward's first charge goes for the wingers.
  - So the formation (defenders in front) means something
    (`test_each_type_beats_the_one_it_counters_with_the_same_money`).
- **Fusion:** three alike of level 1 become one of level 2 (2.6×), and two canteranos fill the
  freed places, so a fusion never costs bodies (`test_a_fusion_makes_the_squad_stronger`). There is
  no level 3.
- **The chant:** three or more bought units of one type get +15% toughness. Committing to a
  type is a plan, not suicide.
- **Stars:** twelve, three per type, each unique in the league. Each has its role's ability:
  - defender (wall): halves its first four hits;
  - forward (ram): its charge hits up to three;
  - winger (double): shoots twice;
  - keeper (saves): gets up twice at full strength.

  Value 19–30 M, multiplier 1.6–2.2, clause 2× value. There is no fichaje estelar: stars turn
  up in the shop (6% a slot).

## 4. The market

- **The shop:** five cards before every asalto. Basic units are unlimited. A reroll costs 2 M, then
  one more each time in the same shop.
- **Card kinds** (from 2.0.4; before, a shop of five single players of four types read the same
  every time):
  - a single player of a type, at its price;
  - a pair of one type, 2 M less than two singles, a step towards a fusion;
  - a promesa: a canterano for 2 M who plays as a bought player from the asalto after the one he
    joins for, and stays over a plain canterano when the squad is full;
  - a star, as before.
  Keepers come single, and no card shows twice in a shop. Each bought player drops onto the pitch.
- **Selling** gives half of what a unit cost back, and a canterano takes its place.
- **Shields:** 5 M raise a star's clause by 10.
- **Clausulazos:**
  - The thief pays the clause and the star crosses at once.
  - The money reaches the victim at their next shop, so a buyout is a tempo play.
  - From 2.0.3, the coming asalto pays for it: the stolen star debuts at half form without its
    ability ("aún no conoce el vestuario"), and the canterano in the victim's gap plays it as a
    bought player ("el canterano se sale"). lillogafe's fired-up stars skip the debut. Before, a
    stolen star won that asalto 95–100% of the time.
  - The player can buy out the duel rival's stars.
  - Rivals can buy out anyone's, even after they are knocked out: all eight keep trading.
- **Economy:**
  - 20 M to start;
  - income per asalto played of 15 M, +3 each time, at most 30;
  - +8 M after a lost asalto (it was 20 M, and losing the first asalto on purpose won 65% of tournaments);
  - interest of 1 M per 10 M saved, at most 3.
- **Order:** every rival shops before the player, so the player sees the line-up they will face
  and can counter it. The last-minute managers shop after the player (§ 8).
- **Random streams:** the draw, each shop, each rival's turn and each battle have their own seed.
  One more reroll never changes the bracket or the battles
  (`test_one_more_reroll_does_not_change_the_bracket_or_the_battles`).

## 5. The duel in the arena

- **An asalto:** both lines walk up and clash. Units hit by the rules of § 3 until one side has
  nobody standing, and the loser loses a heart. If both fall, nobody does. After 40 ticks, the side
  with more health left wins.
- **Hearts:** two each, best of three; at most five asaltos a duel.
- **Determinism.** `game/arena.gd` turns two squads and a seed into an event log, one event per hit:
  attacker, target, damage, fall, getting up, the target's health left, ability.
  `view/arena_view.gd` only replays it, with health bars, a momentum bar and the stars' callouts.
- **Watching:** an asalto lasts about 8 ticks (3 s), plus the walk-up. There are buttons for ×2
  and to skip.

## 6. The setting: a tournament of houses, in football's terms

The genre and the mood come from medieval arena duels. Nothing is taken from any particular game:
no name, art, units or screens.
- **The arena:** a pitch walled in like a tournament ground, with a thin band of stands.
- **The royal box** holds the crying cup and the reporter's desk.
- **Reading the pitch:**
  - team shows on the body and cap, in the seat's colour from the deck; the rival switches to its
    dark away kit when the two home kits would look alike to anyone, as in football;
  - type shows on a coloured disc and a prop (shield, lance, bow, gloves), so colour is never the
    only sign;
  - level shows as size.

  The colours stay apart for every kind of colour vision, checked with `LilloColours` as the repo's
  design guide asks: types, kits on the pitch, both kits of any duel and a star's cap
  (`test_palette.gd`). Plates and the seat buttons use the dark tone behind white text, 4.5:1 or
  more (`test_white_text_reads_on_every_seat_fill`).
- **At the top:** both plates with VS, hearts and the counts by type.

## 7. Making it fun

- **Pace:** a shop is 2–4 taps, a clash about 4 s, a tournament 4–5 minutes.
- **The first tournament teaches by playing**, with no rules screen:
  - the draw puts you against LlorosFabio;
  - he does not shop before the first asalto;
  - the reporter points at the CONTRA card, then at the fusion.
- **Information:** the CONTRA tag and the reporter's tip are always true. Both name the answer to
  the rival's single biggest type, only when the type that beats that answer is under 40% of the
  rival's squad. A tie gives no tip
  (`test_the_counter_tip_answers_the_biggest_type_only_when_it_is_safe`).
- **Surprise:** clausulazos, including late ones; lillogafe's injuries; "se abrió la veda"; the
  stars' abilities.
- **Comebacks:** the repesca, the +8 M after a loss, and interest for whoever saves for a
  buyout. The rates are in § 13.
- **To collect and come back for:**
  - a division to climb;
  - a final won against each of the seven;
  - endings;
  - the nemesis;
  - the weekly jornada.

## 8. The rivals' TOCs

One visible rule each, announced at the draw ("Cazador · Va a por la mejor estrella del
líder"), with one counter.

| TOC | Who | Rule in play | Counter |
|---|---|---|---|
| Farmer | ManuPodcast | Loves stars (2×) and shields every one it holds | Beat it before its stars add up |
| Hunter | LlorosFabio | Buys out only the leader's best star (the squad worth most) and pays clauses most readily | Do not lead with an unshielded star |
| Speculator | excelLucen | Sells its weakest unit and rebuys every shop; never shields | Its stars are cheap to take |
| Patient | pabloChanchus | Never buys out; shields everything; saves | A wall of clauses: beat it on the pitch |
| Last-minute | rubenTodoONada | Shops after you, and goes for the star you just bought or shielded | Buy and shield in the same shop |
| Collector | Nostrajavi | Pays anything for its two favourites (El Pulpo, La Gacela): buys one on sight, and pays its clause about a third of the times it can | Sell it a favourite |
| Arsonist | lillogafe | Its buyout opens the veda (+40% buyouts for everyone that asalto); its power (§ 8b) decides how the star arrives | Let it buy out: half the time it hurts itself |

Tests: `test_rivals.gd` has one per rule.

## 8a. Who you are

On first launch the player picks one of the seven managers or "Invitado". The pick is a seat:
- **Your seat:** your house plays as you.
- **The free seat:** "El Invitado" takes it, a rival with no habit. The reporter never plays (the
  owner's decision).
- **Your lines:** you never hear your own lines. The chronicle and the share are written from your
  seat.

## 8b. Each seat's power

The TOCs only steer the computer. A power is a rule of the game that belongs to the seat, so the
player who sits as Rubén flips Rubén's coin. Each comes from the deck's character; the bad ones
have a good side, so no seat is a punishment. Every draw has its own stream; a boost lasts one
asalto unless it says otherwise, and the managers' squads are never changed by it.

| Seat | Power | Good | Bad |
|---|---|---|---|
| ManuPodcast | Audio de 9:47 | His rival's shop has 4 cards instead of 5 | — |
| LlorosFabio | Info de dentro | Before each asalto, the rival's strongest unit is out partying (−30%), 70% of the time | Otherwise it was a wind-up and the partying unit is his own |
| excelLucen | Inventa la copa | Each asalto, his biggest field type gets +20% | In both teams |
| pabloChanchus | Al límite de lo legal | +4 M of chanchullo every shop | 20% of asaltos, an alineación indebida: one of his bought units sits it out |
| rubenTodoONada | Todo o nada | A coin each duel: TODO, +15% for his whole team | NADA: −12%, but he keeps 8 M more each asalto |
| Nostrajavi | Lo ve clarísimo | When he is the underdog (10% weaker), +15% | When he is the favourite, −5% |
| lillogafe | Gafe | Half his buyouts fire the star up: +50% for the rest of the duel | The other half get injured and miss the coming asalto |
| El Invitado | Recién llegado | +1 M every shop | — |

The numbers are in `catalog.gd` (`POWERS` and the constants under it); `test_powers.gd` has one test
per power. The per-seat balance is in § 13.

## 9. The reporter and the group

- **The tip:** before every shop the reporter gives one true tip (§ 7).
- **Lines:** every manager has real lines by moment (draw, buyout, win, lose; `league-cards-2.0-deck.md`).
  Each is said at most once a tournament (`test_a_line_is_said_once_a_tournament`).
- **The chronicle:** at the end, a front page that mocks el Gran Llorón with their own line, never
  praising the player, with the champion, the runner-up and the last clausulazo.
  - "Compartir en el grupo" opens WhatsApp with it as text (`https://wa.me/?text=`), so it needs no
    plugin and no permission.
  - Sharing it as an image needs an Android share plugin and is a follow-up.
- **The weekly jornada:**
  - The same seed (year and week) and Segunda for everyone.
  - At the end it gives a code: `GL1.<week>.<seat>.<result>.<squads by asalto>.<check>`.
  - Pasting friends' codes builds the jornada's table and brings each friend's real squads back as
    a ghost team in their seat, which cannot be bought from.
  - There is no server. A static `/j/` page on jorgelillo7.github.io, to open codes as links, is a
    follow-up in that repo.

## 10. Art, animation and sound

**Figures and animation.**

| Option | Cost | For | Against |
|---|---|---|---|
| **A. `LilloFigure` units in house colours, moved by `LilloFormation` and drawn with `LilloCrowdView`** (recommended) | Low: all in `lillo_core`, as Summandos' crowds | No assets to fetch; builds and tests in CI; 22 units are far below what Summandos already draws | Cartoon figures, few poses |
| B. A free CC0 character kit, baked with `LilloPoseBaker` into a `LilloAnimatedCrowd`; the stars play the full animation | Medium: pin the model in `models.txt`, bake, repaint in house colours | Real walk, hit and fall poses | A download per build; heavier APK |
| C. A bought pack | Medium | — | Never in the repo; the release becomes Mac-only, as Summandos' |

The prototype was built with **A** (type discs and props, health bars). Every unit on the pitch
is now a footballer from a free kit, as in **B** but whole and animated, since 14 skinned
characters are few enough to animate without baking poses.
- **No free (CC0) footballer pack was found;** the ones on the stores are paid.
- **Kenney's Animated Characters (CC0)** gives one light model with idle, run and jump clips. We
  draw the kit on its skin ourselves, coloured per team by a shader. It is committed whole, being
  small and free, like Summandos' blasters.
- **KayKit Adventurers** (knights, barbarians, rogues, mages) was tried and left out: they are not
  footballers.
- Without the model, the arena draws A's figures. The fans in the stands stay `LilloFigure`. No
  bought packs.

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
repo (`league-cards-2.0-deck.md`, then `assets/deck/league.json`). There is one deck, in the repo. The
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

`engine/league-cards/tools/balance.gd` plays the player's seat with set strategies against the
seven, 300 tournaments per strategy and division. Most strategies are the rivals' own shop rule at
a set skill:
- **random** (skill 0) and **novice** (0.3);
- **normal** (0.6) and **careful** (1.0, shields every star);
- **star hunter**: rerolls for stars;
- **always buys out** the rival's best star;
- **one type only**;
- **passive**: never buys.

Champion rate by division (200 tournaments a row):

| Strategy | Tercera | Segunda B | Segunda | Primera | Champions |
|---|---|---|---|---|---|
| Passive | 0% (Gran Llorón 100%) | 0% | 0% | 0% | 0% |
| Random | 19% | 16% | 14% | 2% | 3% |
| Novice | 21% | 20% | 13% | 3% | 3% |
| Normal | 44% | 43% | 35% | 13% | 9% |
| Careful | 48% | 58% | 48% | 18% | 14% |
| Always buys out | 60% | 58% | 50% | 18% | 14% |
| Loses the first asalto on purpose | 35% | 37% | — | — | 4% |
| Star hunter (rerolls for stars) | 12% | — | — | — | — |
| Only wingers | 38% | 33% | — | — | 7% |
| Only defenders | 2% | — | — | — | — |

What the table shows:
- **Playing well pays,** in every division.
- **Three steps:**
  - Tercera to Segunda is where a newcomer learns: a careful player wins about half, and the
    quarter-final is lost 10–16% of the time.
  - Primera and Champions are the elite: rivals start 10 M richer and pay clauses more readily.
  - The weekly jornada is played in Segunda.
- **Losing on purpose no longer pays.** With +20 M after a lost asalto it won 65% of
  tournaments; with +8 M it is below playing normally.
- **Clausulazos lead in the lower divisions,** where skill-0 rivals never shield, and match
  careful play from Primera up. That is on purpose, since they are the game's joke.
- **Hunting stars with rerolls loses,** and so does one type only.
- **Duels:**
  - a lost first asalto is turned round 30–58% of the time;
  - the first asalto's winner wins 70–80% of duels;
  - about 6 asaltos a tournament for the player, about 8 ticks an asalto. With the walk-up and
    banners, a tournament takes 6–8 minutes.
- **Rivals:** every rival wins 7–16% of the tournaments, and Nostrajavi up to 22% in Champions.
  lillogafe is the weakest (his own jinx); in Tercera excelLucen is.

The table above was measured before the seats' powers (§ 8b). With the powers, each seat was
played by the normal and the careful player (200 tournaments each, their average; `balance.gd`
takes the seat as its fourth argument):

| You play as | Tercera | Segunda | Champions |
|---|---|---|---|
| Invitado | 39% | 29% | 9% |
| ManuPodcast | 41% | 37% | 6% |
| LlorosFabio | 44% | 38% | 14% |
| excelLucen | 44% | 37% | 10% |
| pabloChanchus | 40% | 31% | 10% |
| rubenTodoONada | 37% | 28% | 14% |
| Nostrajavi | 40% | 34% | 15% |
| lillogafe | 35% | 27% | 2–3% |

- **No seat breaks the game:** every seat is within a few points of the guest's in Tercera and
  Segunda.
- **The seat you take leaves the field.** Playing as Nostrajavi removes the strongest rival (18–21%
  in Champions), and playing as lillogafe removes the weakest (6–9%). El Invitado, who takes the
  free seat, saves a fifth of his money so that he is an average rival (12–14% in Champions).
- **lillogafe in Champions is the hardest chair.** His power hardly matters there, since the
  simulated player rarely buys out: it is the field. It is left so on purpose, since the joke is
  that he is gafe.
- **Rivals with powers:** Rubén 7–19%, Nostrajavi 11–21%, Fabio 6–19%, Manu 7–14%, Lucen 3–13%,
  Pablo 3–11%, lillogafe 5–9%, El Invitado 4–14%.
- **Tuning on the way:** Rubén's coin started at +20/−15% and won too much; the guest's bonus started
  at +2 M and won 17–27% as a rival; Javi's favourite penalty started at −10% and punished good
  players; lillogafe's injury lasted the whole duel; Lucen's cup was fixed per duel and helped
  his rivals more than him.

**Champions without buying out (2.0.7).** The 2.0.3–2.0.5 fixes kept correcting buyouts, so
`balance.gd` gained two players that never pay a clause (`normal sin cláusulas`,
`listo sin cláusulas`: the same shop rule with `clause_rate` 0). Champion rate (Gran Llorón rate),
200 tournaments a row, El Invitado's seat:

| Strategy | Tercera | Segunda | Primera | Champions |
|---|---|---|---|---|
| Normal | 37% (2%) | 28% (1%) | 13% (13%) | 11% (16%) |
| Normal, no buyouts | 35% (2%) | 26% (3%) | 9% (15%) | 11% (18%) |
| Careful | 41% (0%) | 34% (1%) | 16% (8%) | 17% (9%) |
| Careful, no buyouts | 39% (1%) | 34% (1%) | 13% (8%) | 16% (9%) |
| Always buys out | 40% (2%) | 28% (0%) | 18% (13%) | 15% (13%) |

- **Buyouts are a joke, not the way up.** A careful player who never pays a clause wins within
  1–3 points of one who does in every division, and always buying out is within noise of careful
  play at 200 runs a row (about ±3 points). Champions is reached by shopping well; no number was changed.
- Primera is the steepest step for everyone (the richer rivals start there), as designed.
- `matchups.gd` at 20/30/45 M: DEF beat FWD 100%, FWD beat WNG 70–92%, WNG beat DEF 64–80% from
  30 M (at 20 M four cheaper defenders still beat three wingers, 88%). One type alone still loses
  whole tournaments (only defenders 2% in Tercera, only forwards 7%, only wingers 21%), so the
  hard DEF > FWD edge does not decide the game; mixing pays.

**Why the numbers moved from the first prototype:**
- The XI became fútbol 7, so a choice weighs.
- Basic units became unlimited, because the shared pool ran dry by the semis.
- Rivals shop before the player, so countering is possible.
- Fusion refills with canteranos and multiplies by 2.6, so it never weakens a squad.
- Stars came down to 1.6–2.2×.
- After the second review: +8 M after a lost asalto, clauses at 2× value, a gentler step between
  divisions, and the richer rivals moved to Primera.
- Forwards lost a little toughness, and defenders gained some.

The 40-tournament check that careful beats random and passive never wins is a GUT test
(`test_balance.gd`); the full table is a tool run, not CI.

**Buyouts, 2.0.3** (a game-design review after "if I steal the keeper I always win"). Any stolen
star, not only keepers, turned the next asalto into a near-certain win: the thief gains a star
worth 2.6–4.8 bought units, the victim keeps a canterano, and the victim cannot answer before the
fight. Measured with the debut (`DEBUT_FORM` 0.5) and the step-up (`STEP_UP` 2.2), 800 tournaments
per cell:

| | Tercera | Segunda | Champions |
|---|---|---|---|
| Normal, before / after | 36% / 37% | 28% / 30% | 6% / 6% |
| Always buys out, before / after | 46% / 40% | 40% / 34% | 10% / 7% |
| Steals keepers only, before / after | 31% / 33% | 21% / 26% | 5% / 5% |
| Duels won after your buyout, before / after | 78% / 65% | 76% / 63% | 65% / 46% |

The asalto right after a buyout: the thief won it 95–100% before, 44–84% after (La Gacela's 84% is
the squad's shape, three singing wingers, not the star). A clause tax (×1.5) and a keeper whose
second save is at half health were measured and rejected: the tax lowers normal play and leaves
the asalto an auto-win, the keeper change does nothing.
