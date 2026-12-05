# Design

## Rules (game/)

- `shootout.gd` resolves a kick from the shooter's card and aim and the keeper's card and dive.
  Picking the wrong side always concedes; stats and tricks decide the close calls. Side 1 is
  either the AI (tournament) or the second player.
- `cup.gd` holds a tournament run as a plain Dictionary saved as JSON: the bracket, the round, the
  cards kept, whether this round's pack was taken, and the tries at the current match. Every
  draw comes from the run's seed, the round and the try, so a retry is a new shootout with the
  same team. Other matches of the bracket are decided from the seed.
- A pack offers three different options: cards whose rarity odds rise round by round, or a
  training boost (+1 level to every shooter, or to the keeper). A repeated card levels up.
- Every team starts with five youth shooters, the youth keeper and its manager's legend card.

## Screens

- Home: the crying-ball art, the title, TORNEO (or CONTINUAR when a run is saved) and
  2 JUGADORES, and the manager chip.
- Two players: a full-screen curtain ("Pásale el móvil a …") between the shot and the dive, so
  the keeper never sees the aim.
