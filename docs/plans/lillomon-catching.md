# Lillomon: how catching works, measured

Read on `feat/lillomon-main-story` (worktree `lillomon-story`). `battle.gd` and `items.gd` are the
same as on `master`, so everything here is what players have today, but for the rod: casting
exists only on this branch. Paths are under
`engine/lillomon/`.

## 1. What the player does

1. Walks in tall grass: one step in 7 meets a wild creature, and 3 steps of calm follow a fight
   (`game/maps.gd:39`, `:46`, `:2285`). One meeting in 20 is the map's rare one (`maps.gd:44`,
   `:2291`). With the rod, one cast in 2 bites and one bite in 20 is the rare one (`maps.gd:42`,
   `:2036-2041`). A wild creature never stands above the player's best minus 1.
2. **Fights it and wins.** Treats cannot be given during the fight: their rows in the bag are
   greyed out (`view/battle_view.gd:1007`).
3. When its health reaches 0 it "gives in" and waits (`game/battle.gd:628-630`). The screen shows
   one button per treat carried, with a word and a colour: "difícil" under 45 %, "posible" under
   70 %, "fácil" from 70 % (`battle.gd:329-331`, `battle_view.gd:808-826`), and "Dejarlo ir".
4. **One offer, once.** It joins, or "se lo come y se va. Qué morro." (`battle.gd:589-597`: the
   offer clears `yielded` either way). There is no second treat in the same fight.

The other way is the dummy (chupete, 150 coins): given **before** the creature is beaten, it joins
at once, always, at level 1, and the fight teaches nothing (`battle.gd:570-585`,
`items.gd:22`). It does not work on the map's rare creature (`battle.gd:571`).

## 2. The formula

`battle.gd:321-325`:

```
chance = species.catch × 1.4 × treat × (1.25 if none of yours fell in this fight)
         kept between 0.05 and 0.95
treat: pipas 1.0 (12 coins) · palomitas 1.35 (30 coins)          items.gd:18-20
```

**What is not in it:** the creature's health (it is always 0 by then: `tests/test_rules.gd:335`
says so), its level, the player's level, the level difference, any state (burnt, soaked…), the
number of stamps, the difficulty setting. Level only matters indirectly: a stronger team wins
without losing anybody, which is the 1.25.

| Species `catch` | How many drawn (of 63) | Pipas, one fell | Pipas, clean win | Palomitas, one fell | Palomitas, clean win |
|---|---|---|---|---|---|
| 0.15 (Tortillín) | 1 | 21 % | 26 % | 28 % | 35 % |
| 0.20 (the rare one-stage ones) | 1, and 6 planned | 28 % | 35 % | 38 % | 47 % |
| 0.25 (starters' lines, the mascot) | 17 | 35 % | 44 % | 47 % | 59 % |
| 0.30 | 7 | 42 % | 53 % | 57 % | 71 % |
| 0.35 | 7 | 49 % | 61 % | 66 % | 83 % |
| 0.40 (the usual wild one) | 20 | 56 % | 70 % | 76 % | 94.5 % |
| 0.45 | 7 | 63 % | 79 % | 85 % | 95 % (cap) |
| 0.50 | 3 | 70 % | 87.5 % | 94.5 % | 95 % (cap) |

Since there is one offer a fight, the unit is **meetings**, not throws. Meetings needed on
average = 1 ÷ chance:

| | Usual creature (0.40) | Rare one (0.20) |
|---|---|---|
| Best case (clean win, palomitas) | 1.06 meetings, 32 coins | 2.1 meetings, 63 coins |
| Clean win, pipas | 1.4 meetings, 17 coins | 2.9 meetings, 34 coins |
| One of yours fell, pipas | 1.8 meetings, 21 coins | 3.6 meetings, 43 coins |

A meeting with a given usual creature costs about 10 steps of grass × the number of species in
that grass (3 to 5). A meeting with the rare one costs 20 fights, about 200 steps of grass: so
**a rare creature takes on average 42 fights in the best case and 71 in the worst**, and one
unlucky child in ten is still without it after 4 sightings in the best case (0.5275⁴ = 8 %), 80
fights.

## 3. Early, middle and late game

Level does not move the chance; what moves is whether the win is clean. Measured with the real
rules (a scratch copy of `game/`, Godot headless, 600 fights a row, the wild creature one level
under the player's best, the player always pressing its hardest hit and never changing creature:
"the child who just attacks"). The copy is deleted.

| Moment | Fight | Won | Clean win |
|---|---|---|---|
| Early: one starter at 6 against a level 5 | against something it does not lose to by element | 91-100 % | same (with one creature, a win is a clean win) |
| | Chispín against Liebarro, Cangrillo against Cardillo (weak by element) | 18 % and 29 % | same |
| Middle: four at 23-25 against a 24 | Cabrasa, Lagarrisco, Estelilla | 100 % | 98-100 % |
| | Cigoña, Erizal, Farolera | 100 % | 49-67 % |
| | Trasnochón, Barrizal | 100 % | 28 % and 5 % |
| Late: six last forms at 43-45 against a 44 | eight of nine species tried | 100 % | 98-100 % |
| | Radiogrillo (beats the lead by element) | 100 % | 2 % |

So for the usual creature (0.40) with pipas the child sees "posible" (56 %) or, after a clean
win, "fácil" (70 %, right on the line), early, middle and late; palomitas (sold from San Fernando on) make it 76 % to
94.5 %. The first hour is the harshest: with one creature, a bad element means losing the fight,
not just the bonus.

## 4. What the child who just throws sees

- Cannot throw at the start. The treat rows are grey; nothing says why until the tip of Aunt
  Tere ("Gánales primero y ofréceles pipas", `game/texts.gd:1608`).
- After winning: "¡X se rinde!" and "Pipas ×5 · posible". One press. The bag flies, the creature
  hops in or eats it and leaves. No shake, no second try, no hint of what would have helped.
- The clean-win bonus is **never said** on screen: the word may change from "posible" to "fácil"
  from one fight to the next and the child cannot know it was because nobody fell.
- With no treats in the bag the creature simply falls, with no offer and no warning
  (`battle.gd:628`).
- A failed offer keeps the whole experience of the win; a catch gives half
  (`battle.gd:60`, `:653`). Fair, but also unsaid.
- A first catch of a species gives a bocata (`main.gd:1628-1634`); one wild win in 4 finds a bag of
  pipas in the grass (`main.gd:9`, `:1658`).

## 5. What a failure costs, and what can never be caught

- A failed offer costs the treat (12 or 30 coins; a trainer pays 6 coins a level) and the
  creature. Nothing else. Losing the fight costs no coins: the team wakes healed where it last
  rested (`main.gd:1436`, `game/save.gd:325`).
- Never caught: a trainer's creature (no offer: `battle.gd:628` asks for `wild`); the rare one
  with a dummy; anything while the bag has no treats.
- The Antiguos carry `catch` 0.0 and the plan says "cannot be caught"
  (`docs/plans/lillomon-stamps-4-9.md:4385`). That holds only because they are never met wild:
  **the formula's floor turns 0.0 into 5 %** (`battle.gd:325`), and `tests/test_rules.gd:109` asks
  every drawn species for a `catch` of at least 0.05, so the day an Antiguo is drawn that test
  fails or the figure gets raised. A trap waiting, not a bug today.
- A caught creature goes to the team (5 at most, `save.gd:13`) or to the box; nothing is lost.

## 6. Judgement

| | Verdict |
|---|---|
| Fun | The idea is warm and right for the age: you do not trap a creature, you beat it and share your snack. But the moment itself is flat: one press, an instant answer, no build-up. |
| Clear | The three words and colours are good. The rule that matters most (win without losing anybody) is invisible, and so is "no treats, no offer". |
| Fair | Yes for every creature that comes out all the time, whatever its figure (one to three meetings, and the next one is a few steps away). No for a map's rare one: 5 % of meetings and then 28-47 %, with nothing the player can do after palomitas. That is a lottery of 40 to 70 fights. |
| Distinct | Yes. No ball, no "weaken but do not knock out", no throwing again and again, health and states do not count. The genre leader, Temtem, Coromon and Palworld all throw a device at a weakened creature. The nearest relatives are the older "feed it and it may join after the fight" games (Dragon Quest Monsters' meat, Yo-kai Watch's food): ours differs in that the food comes after the win, once, and that a clean win counts. Worth knowing, not worth changing. |
| Holds for a legendary? | Half. The good half: a creature that can only be offered a treat after a fair win, where changing creature in time is the skill, is a better legendary fight than forty throws. The bad half: one offer a meeting with a cap of 95 % means a legendary met once could be lost by a 5 % roll, and a `catch` of 0.20 would mean 53 % failures with nothing to do about it. So a legendary needs (a) a meeting that comes back until it is caught and (b) a chance that rewards what the player did, which is what improvement 1 gives. |

## 7. Improvements (three, all small, all read by old saves)

| # | Change | Cost | Risk |
|---|---|---|---|
| 1 | **It remembers who fed it.** Each failed offer to a species adds 0.15 to the next offer to that species, until one joins. Rare one, clean win and palomitas: 47 %, 62 %, 77 %, 92 % (on average 1.8 sightings instead of 2.1; still without it after 4 sightings: 0.35 % of games instead of 8 %). Text when it happens: "Te suena de algo. Se acerca más." | About 15 lines in `battle.gd` and `main.gd`, 2 tests, 2 text keys. Kept as a count beside the flags (`fed_<species>`), read with 0 when absent: no change of save format. | Palomitas matter a little less; the cap of 95 % stays. The usual creatures barely change (they are caught at the first or second meeting anyway). |
| 2 | **Say the two hidden rules.** When the creature gives in: "Nadie de los tuyos ha caído: se fía más de ti." or "Ha caído uno de los tuyos: desconfía un poco."; with no treats: "No te queda nada que ofrecerle." And half a second of doubt before the answer (the creature sniffs the bag). | 3 text keys in two languages, about 10 lines in `battle_view.gd`. No rule changes, nothing saved. | None for balance. One more line to read per catch: keep each under 40 characters. |
| 3 | **Zero means never.** A species with `catch` 0.0 does not give in and is never offered a treat; the test of 0.05 applies to species above 0. | 2 lines in `battle.gd`, 1 test. | None today (no such creature is met wild). It closes the trap of section 5 before the Antiguos are drawn. |

Not proposed: making health or states count (it would turn the method into the genre's), more
than one offer a fight (it would turn the moment into the lottery it avoids), and a "favourite
food" for each species (nice, but it is Yo-kai Watch's rule).
