# lillomon: trainers ask before they fight

## Why

Speaking to a trainer started the fight at once: a player who only wanted to hear them, or whose
team was hurt, was in a fight they had not chosen. The owner asked for trainers to ask "¿Combate?"
first. Nothing on the map told a trainer from a neighbour either.

## What changes

- **A question in the dialogue.** After their own lines a trainer asks "¿Combate?" with two
  answers, "Sí" and "Ahora no". The focus waits on "Ahora no"; B, Escape and the phone's back
  button mean no; a tap on the text answers nothing.
- **A no costs nothing.** The trainer says a short line, no flag is set, no coin moves, and they
  ask again the next time.
- **Who may be declined.** Every route trainer, the leader's apprentices, the leader and the
  rival's second fight. The rival's first fight at the farm is part of the opening and is not asked.
- **No soft-lock.** Declining the rival leaves him at the station and the road to San Fernando
  shut; declining the leader leaves the stamp unwon. Both ask again.
- **A mark over whoever would fight.** A small bubble with crossed blades hangs over each unbeaten
  trainer who would fight if asked now (the leader only once her apprentices are beaten, the rival
  while he waits). It goes when they are beaten.

## Out of scope

- A third answer that bets the trainer's prize: see `../lillomon-fight-bets/proposal.md`.
- Trainers who walk up to the player on sight: the owner asked for the opposite.
