# league-cards 2.0: El Gran Llorón, a knockout tournament in an arena, in Godot

## Why

Today league-cards is a *Reigns* in Compose: one card at a time, four meters that end the season
at 0 or 100, rivals that are only numbers in a table. The league's members write the cards but
never play against you, and the four meters take a rules screen to explain.

The league's members are the joke. A game where each of them is an opponent, playing the market
the way they really play it, and where you watch your squad clash with theirs, is funnier and
simpler: one currency, one opponent at a time, a few decisions you can see on the pitch.
And because the players are friends in one WhatsApp group, what the game sends back to that
group matters as much as the game.

## What changes

- **A Godot game.** league-cards moves to `engine/league-cards/`, the repo's second Godot game
  after Summandos, on the shared addon `engine/core/addons/lillo_core`. It stays the same Play
  app (`com.jorgelillo.leaguecards`): today's players get it as an update. `apps/league-cards`
  stops growing and is retired once 2.0 is live.
- **El Gran Llorón**: a knockout tournament of eight seats, run by the computer, offline. The
  seats are the league's seven and a guest; the player picks who they are and takes that seat.
  - The bracket is drawn from the tournament's seed: quarter-finals, semi-finals, final.
  - The four who fall in the quarter-finals play **la Repesca de los Llorones**. Its two losers
    meet in the **final del llanto**, and its loser is **el Gran Llorón**.
  - You always play two or three duels.
- **A duel is a clash in an arena**, seen from above, in the style of a medieval tournament, with
  the stands, the names with VS and the hearts at the top.
  - Both sides are seven-a-side squads in rows by type: defenders, forwards, wingers and a keeper,
    in a triangle where each beats the next.
  - The squads clash on their own, asalto after asalto: two hearts each, best of three.
- **A shop before each asalto**, as in the PvP card games. It has five cards, and you can reroll,
  sell, shield, and buy out a rival's star by paying their clause. Three alike fuse into a
  stronger one.
  - Twelve unique stars, each with an ability.
  - The rivals shop first, so you see what you will face.
  - Money comes from the asaltos, with interest for saving and a catch-up after a loss.
- **Each rival has a TOC**, one visible rule for how it plays the market:
  farmer, hunter, speculator, patient, last-minute, collector, and arsonist.
- **Each seat has a power** from its deck character, with a good and a bad side, for whoever sits
  there, the player included: Manu's endless audio, Fabio's insider tip, Lucen's invented cup,
  Pablo's chanchullos, Rubén's coin, Javi's predictions, lillogafe's jinx (half his buyouts miss
  an asalto injured, half fire up) and the guest's small bonus.
- **Each team plays in its deck colour**, with a dark away kit when two look alike.
  - All eight keep trading after they are knocked out.
- **The reporter narrates.** He is the league's chronicler and does not play. He gives a true tip
  before each shop, and at the end writes a chronicle that mocks el Gran Llorón, which you share to
  the group.
- **Divisions instead of a difficulty setting.** Tercera to Champions, climbing with a title and
  dropping with the Gran Llorón title.
- **The weekly jornada**: the same tournament for everyone, with codes pasted into the group that
  build the table and bring friends' real squads back as ghost teams.
- **One deck, public, with the league's real nicknames.** The private deck is retired. A short
  selection of its lines (the managers' and the reporter's) becomes the game's public content in
  this repo. This is the owner's decision, with the managers' consent; it is recorded in
  `docs/decisions.md` so nobody hides the deck again "for privacy". Sensitive lines stay out.
- **A new icon.**

## What stays and what goes

| | |
|---|---|
| Stays, rewritten in Godot | The managers' real lines, endings and records to collect (new ones), the reporter |
| Moves over from 1.x | The player's record (seasons played, titles, endings seen, achievements) as "Clásico", if the spike in `design.md` § 11 shows Godot can read the 1.x save |
| Goes | Swipe cards with follow-ups, the four meters and their ten endings, the 19-matchday season, the private deck and everything that packs it |

## At a glance

| | Today (1.x, Compose) | El Gran Llorón (2.0, Godot) |
|---|---|---|
| Opponents | Numbers in a table | The league's seven, each with a TOC |
| A round | Swipe one of three cards | A shop, then the squads clash in the arena |
| Length | 19 matchdays (short: 10) | 2 or 3 duels (~4–5 min) |
| Meters | Money, squad, patience, tears | Money, and two hearts a duel |
| Ends | A meter at 0/100, or the last matchday | Champion … el Gran Llorón |
| Deck | Sample in the repo, private deck outside | One public deck |

Capabilities: `league-cards/season` removed; `league-cards/tournament` and
`league-cards/rivals` added; `league-cards/trophies` rewritten. The approach, the options and the
recommendations are in `design.md`; the selection of real lines in `deck-selection.md`. A playable
prototype of all of it is in `engine/league-cards/` (package `…leaguecards.maqueta` until the
release task).
