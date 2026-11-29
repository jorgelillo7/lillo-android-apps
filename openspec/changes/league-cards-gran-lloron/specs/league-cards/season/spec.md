# Delta: league-cards/season

The season capability goes with the Compose app. Its spec is removed in the retirement change,
once 2.0 is live (`design.md` § 12); until then 1.x keeps it.

## REMOVED Requirements

### Requirement: The deck is data, validated, and the private one never ships
**Reason:** one public set of lines in `catalog.gd`, from `deck-selection.md`.

### Requirement: A season has a length, and a short one keeps the late cards
**Reason:** no seasons; a tournament is a knockout (`tournament`).

### Requirement: Choices decide the meters, the story and the end
**Reason:** no swipe cards, follow-ups, gambles or four meters; decisions are the shop's
(`tournament`).

### Requirement: Chat lines do not repeat until they run out
**Reason:** moved to `rivals`: real lines by moment, each once a tournament.

### Requirement: A whole season can be played and recorded
**Reason:** replaced by the tournament's requirements and the smoke test.

### Requirement: The rules are open for a new player, folded for a returning one
**Reason:** replaced by the first tournament that teaches by playing (`tournament`).
