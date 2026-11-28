# league-cards 2.0: El Gran Llorón, a knockout tournament in an arena, in Godot

## Why

Today league-cards is a *Reigns* in Compose: one card at a time, four meters that end the season
at 0 or 100, rivals that are only numbers in a table. The league's members write the cards but
never play against you, and the four meters take a rules screen to explain.

The league's members are the joke. A game where each of them is an opponent, playing the market
the way they really play it, and where you watch your XI clash with theirs, is funnier and
simpler: one currency, one opponent at a time, a few decisions you can see on the pitch.

## What changes

- **A Godot game.** league-cards moves to `engine/league-cards/`, the repo's second Godot game
  after Summandos, on the shared addon `engine/core/addons/lillo_core`. It stays the same Play
  app (`com.jorgelillo.leaguecards`): today's players get it as an update. `apps/league-cards`
  stops growing and is retired once 2.0 is live.
- **El Gran Llorón**: a knockout tournament of eight managers, you (the eighth) against the
  league's seven, run by the computer, offline. The bracket is drawn from the tournament's seed:
  quarter-finals, semi-finals, final. The four who fall in the quarter-finals play **la Repesca de
  los Llorones**; whoever loses its final is **el Gran Llorón**. You always play two or three
  duels.
- **A duel is a clash in an arena**, seen from above, in the style of a medieval tournament: the
  managers are the lords of their houses, the stands are full, names with VS and hearts at the
  top. Your XI and the rival's line up in rows and clash on their own, asalto after asalto; two
  hearts each, best of three.
- **The market comes before each clash.** Three of each XI are *stars* with a release clause and
  a special ability. You play a card from a hand of three (sign, buy out a rival's star by paying
  their clause, shield, sell, a tactic), and you see it on the pitch: a signed star walks on, a
  bought-out one changes sides.
- **Each rival has a TOC**, its market habit (farmer, hunter, speculator, patient, last-minute,
  collector, arsonist): it decides what the computer does and what it says.
- **The reporter narrates**: the league's chronicler, who does not play, tips you off before the
  market, comments the asaltos, and writes each round's headline and the final chronicle you
  share.
- **One meter**: money. The joker becomes the **fichaje estelar** (once a tournament, the best
  free star for nothing).
- **One deck, public, with the league's real nicknames.** The private deck is retired. A short
  selection of its lines (the managers' and the reporter's) becomes the game's public content in
  this repo. This is the owner's decision, with the managers' consent; it is recorded in
  `docs/decisions.md` so nobody hides the deck again "for privacy". Sensitive lines stay out.
- **A new icon.**

## What stays and what goes

| | |
|---|---|
| Stays, rewritten in Godot | Group chat after each round, endings and achievements to collect (new ones), a tournament that resumes exactly, both looks, the rules folded for a returning player, the reporter |
| Moves over from 1.x | The player's record (seasons played, titles, endings seen, achievements) as "Clásico", if the spike in `design.md` § 11 shows Godot can read the 1.x save |
| Goes | Swipe cards with follow-ups, the four meters and their ten endings, the 19-matchday season, the private deck and everything that packs it |

## At a glance

| | Today (1.x, Compose) | El Gran Llorón (2.0, Godot) |
|---|---|---|
| Opponents | Numbers in a table | The league's seven, each with a TOC |
| A round | Swipe one of three cards | A market card, then the XIs clash in the arena |
| Length | 19 matchdays (short: 10) | 2 or 3 duels (~3–4 min) |
| Meters | Money, squad, patience, tears | Money, and two hearts a duel |
| Ends | A meter at 0/100, or the last matchday | Champion … el Gran Llorón |
| Deck | Sample in the repo, private deck outside | One public deck |

Capabilities: `league-cards/season` removed; `league-cards/tournament` and
`league-cards/rivals` added; `league-cards/trophies` rewritten. The approach, the options and the
recommendations are in `design.md`; the selection of real lines in `deck-selection.md`.
