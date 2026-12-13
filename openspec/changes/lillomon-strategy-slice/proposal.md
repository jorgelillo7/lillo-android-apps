# lillomon: states you can plan around, and a technique used on the map (0.15)

Status: **agreed with the owner, being built** on `feat/lillomon-32`. Each piece moves into
`openspec/specs/lillomon/` with the commit that builds it; this folder is deleted when the last
one lands.

## Why

A fight's strategy lives in breath and rest, the choice of rank and changing creature. States are
the weak part: there are four, they arrive by chance (10 to 40 in 100) and one technique reads
them, so nobody can plan around one. Outside a fight what a creature knows does nothing at all.

## What changes

In this order; each step is measured with `tools/playthrough.gd` before the next.

1. **The simulation first.** A player and a foe that use the new pieces, or everything after
   would look balanced because nobody plays it. With no new piece in the game the numbers are
   the ones of today, figure for figure.
2. **Four states** that work on what is ours, one slot as today:
   - *Sofocado* / Winded (3 turns): no breath back at the end of the turn, and a rest gives half
     of what it would.
   - *Asustado* / Spooked (2 turns): its highest unlocked rank is out of reach (nothing at rank 1).
   - *Deslumbrado* / Dazzled (2 turns): its hits are never strong by element and never critical.
   - *Fichado* / Marked (3 turns): the next hit it takes is critical, and that spends the state.
3. **Sure-mark support techniques**: a soft hit (power 25/35/50, cost 2/3/5) that always leaves
   its state, and *Fichar* / Single Out (goes first, power 20, cost 3) that leaves Fichado. They
   are flagged as support: a creature left to itself keeps its main hits and uses a support
   technique only in its third place, and the champion's builder does the same.
4. **From the start**: each starter learns one support technique at level 6 (Cangrillo the water
   mark; Chispín and Lagarroca Fichar). Hilaria is tuned again so the simple and the thinking
   player win 42 and 68 in 100 on normal, each within 4, and the other fights of the first stamp
   stay within 3 of today's.
5. **A technique on the map, first slice**: a dry bramble shuts a corner of La Cañada with a
   prize behind it. Facing it, the action button lists only what can open it: each creature of
   the party with each technique it has learnt (chosen for fights or not) of fire or metal whose
   rank is high enough, with what it costs. One tap: the creature spends that breath and the
   bramble is gone for good. With nobody able, one line hints at the element; a creature short
   of breath shows greyed. Breath is the fight's own and is no longer always full on the map:
   it comes back 1 for every 4 steps, in full on a bench, at the vet's and with a canteen. The
   refill at the end of a fight stays, so no fight's numbers move.

No duendes, no new element, no fourth technique slot, no second state slot.

## Requirements and scenarios

Each names the test that will prove it.

### Fights: the new states
- **WHEN** a winded creature ends a turn **THEN** it gets no breath back; **WHEN** it rests **THEN** it gets half of a rest's breath
- **WHEN** a spooked creature of rank 2 picks a technique **THEN** rank 2 cannot be chosen or paid for, and at rank 0 nothing changes
- **WHEN** a dazzled creature hits a foe weak to its element **THEN** the hit counts as plain, and it is never critical
- **WHEN** a marked creature is hit **THEN** the hit is critical and the mark is gone; unhit, it goes after 3 turns
- **WHEN** a creature has a state **THEN** a new one does not replace it, as today, and a wedge of tortilla, Amanecer and the don Sacudida work on the new ones
- *Verifies:* `test_a_winded_creature_gets_no_breath_back_and_half_a_rest`,
  `test_a_spooked_creature_cannot_reach_its_highest_rank`,
  `test_a_dazzled_creature_hits_plain_and_never_critical`,
  `test_a_marked_creature_takes_one_critical_hit`, `test_every_state_has_its_words_and_its_chip`

### Creatures: support techniques
- **WHEN** a sure mark lands **THEN** its state is left every time, at every rank
- **WHEN** any creature of the bestiary is left to itself at any level **THEN** its two main hits are the ones it had before support techniques existed
- **WHEN** the champion's team is built **THEN** no support technique takes the place of a hardest hit
- **WHEN** a starter reaches level 6 **THEN** it learns its support technique, and the names pass the uniqueness and button tests
- *Verifies:* `test_a_sure_mark_always_leaves_its_state`,
  `test_a_support_technique_never_takes_a_main_hit_s_place`,
  `test_each_starter_learns_a_support_technique_at_level_six`

### Fights: who uses them
- **WHEN** a foe that plays with its head has a support technique, the player's creature has no state and it cannot finish it this turn **THEN** it may open with the mark
- *Verifies:* `test_a_foe_with_its_head_opens_with_a_mark_when_it_pays`

### Story: the bramble of La Cañada
- **WHEN** the player faces the bramble and presses the action **THEN** the menu lists only the party's learnt techniques of fire or metal at the rank it asks, each with its creature and cost
- **WHEN** nobody in the party has one **THEN** one line says it is dry and would burn, and nothing opens
- **WHEN** one is chosen **THEN** that creature pays the breath, the bramble is gone, the game is saved and it stays gone on loading
- **WHEN** its creature has too little breath **THEN** the row is greyed and does nothing
- **WHEN** the player walks 4 steps **THEN** each creature gets 1 breath back, never over its top; a bench, the vet and a canteen fill it; a won or lost fight fills it as today
- **WHEN** a game begins with any of the three starters **THEN** something met before the bramble can open it
- *Verifies:* `test_the_bramble_lists_only_what_can_open_it`,
  `test_nobody_able_gets_a_hint_and_the_bramble_stays`,
  `test_opening_the_bramble_costs_breath_and_is_kept`,
  `test_breath_spent_on_the_map_comes_back_walking_and_on_a_bench`,
  `test_every_starter_can_open_the_bramble_with_what_the_road_gives`

## How it is measured

`tools/playthrough.gd -- duel` and `-- champion` before and after each step. Step 1 and step 5:
identical output. Steps 2 and 3 with nothing learnt before level 14 except step 4's three
techniques. Step 4: Hilaria 42 ±4 / 68 ±4 on normal, the rest of the first stamp ±3, and against
the champion no level-50 player above the cheese player's present 12 in 100 by more than a few.

## Out of scope

Reactions between a state and an element, the hour of the day, new dons, trainers with a written
plan, other kinds of obstacle and closed rooms: stamps 2 and 3 (see `PENDING.md`).
