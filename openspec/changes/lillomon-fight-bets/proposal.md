# lillomon: betting coins on a fight (evaluation, not built)

Status: **evaluated only**. Nothing here is implemented. It needs the owner's decision on the
content rating before any code.

## Why

The owner asked whether a trainer's "¿Combate?" could take a bet. Trainers now ask before they
fight ("Trainers ask first" in `openspec/specs/lillomon/story/spec.md`), so a third answer has a place to live. The question is whether
a bet has stakes in this game, and what it does to the rating on Google Play.

## The design that fits

- **A third answer.** "¿Combate?" offers "Sí", "Apostar" and "Ahora no". The focus still waits on
  "Ahora no"; B still means no.
- **The stake is the trainer's own prize**, capped at the coins the player holds. A trainer who
  pays 48 takes a stake of 48, or of 20 from a player who holds 20. The player can never owe.
- **Win**: the prize and the stake again (twice the prize at a full stake). **Lose**: the stake
  goes, and the player wakes where they last rested, as after any lost fight.
- **Once per trainer.** Trainers fight once, so a game holds at most eleven bets: the rival's second
  fight, nine route trainers and apprentices, and the leader. The rival's first fight is not asked
  and takes no bet.
- **No chance game, no odds table, no purchasable coins.** The only thing wagered on is the
  player's own fight, played by the player. Coins are never bought with money and never leave the
  game.
- **Layout.** Three answers at 170 px each do not fit an upright phone (540 px wide): the row needs
  narrower buttons or "Apostar" on a row of its own. `LillomonDialog.ask` already takes any number
  of answers.

## What the simulation says (tools/playthrough.gd, after this night's balance)

Coins a game can earn without bets: **570** (pocket money 30, the rival 18 + up to 54, nine
trainers 402, the leader 66). Spent in a simulated game: the vet 105 to 155; the shop 5 to 9 for a
bot that buys only treats, 200 to 270 for one that also buys tortilla wedges. Held at the stamp:
about 425 (buys treats only) or 155 to 255 (buys tortilla). The bot starts buying wedges two
trainers before it reaches the shop that sells them, so its shop spend is a little generous.

Prizes that could be staked: 522 in all (rival 54, trainers 24, 30, 36, 48, 48, 48, 54, 54, 60,
leader 66). Fights won of 100 with the team the route brings:

| | normal, hardest-hit bot | normal, thinking bot | tough, hardest-hit bot | tough, thinking bot |
|---|---|---|---|---|
| route trainers and apprentices | 81 to 100 | 95 to 100 | 1 to 100 (most 45 to 95) | 43 to 100 (most 70 to 100) |
| the rival's second fight | 100 | 100 | 100 | 100 |
| the leader | 26 to 44 | 65 to 75 | 0 to 25 | 35 to 72 |

So on normal a bet on a route trainer is nearly free money: staking everything adds about
+400 coins to a 570-coin game, and only the leader is a real wager. On tough the stakes are real
throughout. A lost fight can be retried at once, with no bet left to lose, so a bet never blocks
the way.

## The coin sinks it needs first

Today the only things worth saving for are the tortilla wedge (45), palomitas (30) and the canteen
(25); mum and Aunt Charo refill bocatas and pipas for nothing. A bet that can double income to
about 1,000 coins has nothing to spend it on. Before a bet ships, at least two of:

1. **A paid return fight**: a beaten trainer fights again for a fee, for experience and no prize.
   It gives a team fight to train on, and is where bets could go on past the first eleven.
2. **Something dear and lasting**: a second bag row, a bigger box page, or a hero outfit (art).
3. **A technique tutor** who re-teaches a dropped technique for coins.
4. **The train**: a ticket between Coslada Central and the station, later between towns.
5. **Prices that rise with the stamps held**, so later towns keep coins scarce.

## Google Play's content rating

What Google and the rating bodies publish (read 13 Dec 2026; the quotations are excerpts, with
`[...]` where words are left out):

- Google Play's gambling policy is about real money. It bars "content or services that enable or
  facilitate users' ability to wager, stake, or participate [...] (including in-app items purchased
  with money) [...] to obtain a prize of real world monetary value", and lists as a
  violation "Apps that accept or manage wagers, in-app currencies, winnings, or deposits in order
  to gamble for, or obtain a physical or monetary prize."
  ([Real-Money Gambling, Games, and Contests](https://support.google.com/googleplay/android-developer/answer/9877032?hl=en)).
  Lillomon's coins are not bought, not cashed and win nothing outside the game, so this policy is
  not engaged. The same page names "simulated gambling content (for example, social casino apps;
  apps with virtual slot machines)", but only as something an app showing gambling **ads** must not
  contain.
- The ratings Google shows describe simulated gambling at these levels: ESRB Teen "May contain
  violence, suggestive themes, crude humor, minimal blood, simulated gambling"; PEGI 12 "nudity of
  a slightly more graphic nature and simulated gambling"; IARC generic 12+ "Non-graphic nudity,
  mild language and simulated gambling are also permitted"
  ([Apps & Games content ratings on Google Play](https://support.google.com/googleplay/answer/6209544?hl=en)).
- PEGI's own page is stricter and newer: "If a game contains themes that prominently reference
  gambling, it gets a PEGI 12", and "Simulation of gambling, like games of chance that are normally
  carried out in casinos or gambling halls, [...] will be classified with a PEGI 18"
  ([PEGI: what do the labels mean](https://pegi.info/what-do-the-labels-mean)).
- Not checked at its source: a search summary said Google's Families policy bars real or simulated
  gambling in apps directed at children. Read that policy before any build with a bet, and compare
  with the rating the account's other games hold.

Not found: the wording of the questionnaire's own gambling question in Play Console. It has to be
read when the rating is filled in, and answered as it is asked: "misrepresentation of your app's
content may result in its removal or suspension".

**Reading.** A stake on the player's own fight is not a casino game or a game of chance, so PEGI's
18 does not describe it. But the word "apostar", a "bet" button and a stake are a theme that
"references gambling", which is PEGI 12 territory, and a questionnaire that asks about wagering
virtual currency would have to be answered yes. Lillomon without bets should rate PEGI 3 or 7
(cartoon fights). A bet risks moving a game drawn for children to 12.

## Recommendation

1. **Do not ship a bet in the first open test.** It has no stakes on normal until the sinks exist,
   and it puts the rating at risk for the release that sets the game's first rating.
2. If it is built later, build it as **a challenge, not a wager**: the trainer offers "doble o
   nada" on their own prize, the word "apostar" and any casino image stay out, and it comes with
   sinks 1 and 2 above.
3. Before uploading a build with it, **fill in the questionnaire in a draft and read the gambling
   question**. If an honest answer moves the rating above the one the game has without it, drop the
   feature or keep it out of the Play build.
4. Never sell coins. The day coins can be bought, the gambling policy quoted above applies in full.
