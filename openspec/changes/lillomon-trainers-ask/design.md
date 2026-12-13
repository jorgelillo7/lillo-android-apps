# Design

- `LillomonDialog.ask(speaker, portrait, lines, answers, refusal)` shows the lines as `say` does
  and, once the last one is typed, a button for each answer above the box; it emits
  `answered(index)`. The answers take no press for their first 0.3 s, so a tap meant to hurry the
  text cannot choose "Sí"; the refusal is exempt, so back always works.
- The buttons exist only while a question waits, so `LillomonKeys` (which gives the focus to the
  buttons of the screen on top) needs no change: the refusal carries its `LEAD` mark.
- `main.gd` asks through `_ask_to_fight` in `_challenge` and `_rematch`; `_back` answers a waiting
  question with its refusal before anything else.
- The mark is drawn in code (`LillomonWorld.FIGHT_MARK`), a child of the person's sprite, so it
  needs no asset and follows a person who walks. `main.gd` decides who carries it (`_mark_fights`),
  since the world does not know the story's flags.
- The refusal line is `<id>_no` when the trainer has one (`hilaria_no`, `rival_again_no`), else one
  of three shared `fight_no` lines.
