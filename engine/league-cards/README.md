# League Cards 2.0: El Gran Llorón

The Godot version of League Cards ("¿Quién llora esta jornada?"). Eight seats of the league go into
a knockout, each with its own habit (TOC). A shop opens before every asalto, and the clash plays out
in an arena seen from above. Whoever loses twice ends up in the final del llanto, and its loser is
el Gran Llorón. Design and decisions: [docs/plans/league-cards-2.0.md](../../docs/plans/league-cards-2.0.md)
(the deck's lines: [league-cards-2.0-deck.md](../../docs/plans/league-cards-2.0-deck.md)); behaviour:
[openspec/specs/league-cards/](../../openspec/specs/league-cards/).
Look: [DESIGN.md](DESIGN.md). Commands: [OPERATIONS.md](OPERATIONS.md).

**Status: on Google Play since 2.0** (`com.jorgelillo.leaguecards`, versionCode 11), as an update
of the Compose card game 1.x, signed with the same upload key.
- Everyone starts afresh: 2.0 does not read what 1.x saved (2.0 and 2.0.1 did, to show a veteran
  line; the owner chose a clean start from 2.0.2).
- User-data backup is on, as in 1.x.
- The Compose card game (1.x) is retired from the repo; its history is in `release-notes.md`.
- The icon is the crying cup from the royal box (`tools/generate_icon.py`); the Play listing's
  texts and graphics are in `play/src/main/play/listings/` (`tools/capture_store_screenshots.sh`,
  `tools/generate_store_assets.py`).

## How it plays
- **Who you are.** On first launch the player picks one of the seven managers or "Invitado". That
  seat is theirs, and the free one goes to "El Invitado", a rival with no habit. The reporter is in
  the game but never plays.
- **The tournament** runs over three rounds:
  - quarter-finals;
  - semis, plus the Repesca de los Llorones for the quarter-final losers;
  - the final, plus the final del llanto between the two who lost the repesca.

  Everyone plays two or three duels.
- **A duel** is best of three asaltos (two hearts each). Before each asalto there is a shop with
  five cards, a reroll that costs more each time, selling, shields and clausulazos. A card is one
  player, a pair of one type at a discount, or a promesa: a 2 M canterano who plays as a bought
  player from his second asalto.
- **The economy:**
  - 20 M to start;
  - income that grows with each asalto (15, 18, 21… up to 30);
  - +8 M after losing an asalto;
  - interest of 1 M per 10 M saved, at most 3;
  - a clausulazo's money reaches the victim at their next shop.
- **Seven-a-side squads:** a keeper and six players. There are three field types in a triangle
  (defender › forward › winger › defender, 1.32×), plus the keeper.
  - Three alike fuse into a level-2 unit, and two canteranos fill the gap.
  - Three or more bought units of one type get the chant (+15% toughness).
  - Some mixes play better together (synergies): two wingers and a forward, two defenders and two
    forwards, or a defender, a forward and a winger each give the squad a bonus.
  - Once per asalto a side can call the ¡VAMOS! rally: every player standing heals 30% of his
    toughness and hits 35% harder for two turns. Rivals call it when their team falls under 60%.
  - Twelve stars, each unique in the league, each with its role's ability.
- **Each seat has a power** from its deck character, with a good and a bad side, for whoever sits
  there, the player included (`docs/plans/league-cards-2.0.md` § 8b): Manu's audio, Fabio's insider tip, Lucen's cup,
  Pablo's chanchullos, Rubén's coin, Javi's predictions, lillogafe's jinx, the guest's bonus.
- **Each team plays in its deck colour**, with a dark away kit when two look alike (DESIGN.md).
- **The rivals' TOCs** each show one rule. All eight keep trading after they are knocked out, and
  their clausulazos can hit anyone. Rivals shop before you, so you see their line-up for the asalto,
  except the last-minute one, who shops after you.
- **Difficulty:** five divisions (Tercera to Champions) that adapt by themselves. A title moves you
  up, the Gran Llorón title moves you down. Rivals get sharper by round and by division, and from
  Primera they start richer and pay clauses more readily.
- **The group:** a chronicle front page that mocks the Gran Llorón, shared to WhatsApp as text.
- **The weekly jornada** is the same for everyone: same seed, Segunda. It gives a code to paste
  into the group. Pasting a friend's code builds the jornada's table and brings their real squads
  back as a ghost team in your jornada.

## Layout
```
main.gd            screens and flow: home, who you are, draw, shop, fight, end, jornada table
game/              rules, no nodes: catalog (every number and name, the powers), arena (the asalto as an
                   event log), market, ai (shop and TOCs), tournament, progress, chronicle, palette
view/              arena_view (3D arena, squads, replay), models (the footballers), kit.gdshader
                   (team colours on the kit), card_face.gdshader (a card's face), shop_card (a shop
                   card), android (the opened link and the share sheet), ui (labels, buttons, cards, triangle)
assets/players/    Kenney's Animated Characters (CC0, with its licence) and the kit drawn on it
assets/stadium/    the stadium models (.glb)
tools/generate_kit.py  draws the kit and its mask on Kenney's skater skin
tests/             GUT: scripts/engine-test.sh engine/league-cards
tools/balance.gd   plays many tournaments with set strategies (OPERATIONS.md)
tools/matchups.gd  same-money squads of one type against each other
addons/lillo_core  link to engine/core/addons/lillo_core (fonts, figures, crowds, theme, fx)
```
