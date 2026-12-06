# Capability: tournament-menu

What the tournament screen's "more" menu does: draw again, undo a Swiss round, export, delete.

- **Source:** `apps/tournaments/app/` (`ui/tournament/TournamentScreen.kt`, `ui/tournament/Export.kt`),
  `core/platform` (`shareImage`), `apps/tournaments/domain/` (`Tournaments`)
- **Verified by:** `apps/tournaments/app/src/test/` (`TournamentMenuTest`), `core/platform/src/test/`
  (`ShareImageTest`)

---

### Requirement: Draw again and undo a round only while nothing is lost

"Draw again" SHALL be offered only while no result is in, and it SHALL keep the players, bump the
revision and draw anew. "Undo the last round" SHALL be offered only for a Swiss past its first
round and none of that round's results in, and SHALL remove only that
round's pairings.

A result is the players' work: a redraw or an undo that threw it away would be a trap in a menu.

#### Scenario: redraw and unpair
- **WHEN** a knockout with no result is open **THEN** "Draw again" is offered, and choosing it keeps the players and raises the revision by one
- **WHEN** a knockout has a result **THEN** "Draw again" is not offered
- **WHEN** a Swiss has its second round paired and no result in it **THEN** "Undo the last round" is offered and removes that round and nothing else
- **WHEN** the second round already has a result, or only the first round exists **THEN** "Undo the last round" is not offered
- *Verifies:* `theRedrawIsOfferedOnlyBeforeAnyResultAndDrawsAgain`, `withAResultInThereIsNoRedraw`,
  `theLastSwissRoundCanBeUnpairedUntilAResultIsIn`, `withAResultInTheRoundThereIsNoUnpair`,
  `theFirstRoundCannotBeUnpaired`

### Requirement: Delete asks first

Delete SHALL open a confirmation naming the tournament; only its confirm button SHALL delete,
once, and Cancel SHALL leave the tournament as it was.

#### Scenario: deleting
- **WHEN** Delete is chosen and then Cancel **THEN** the confirmation closes and nothing is deleted
- **WHEN** Delete is chosen and confirmed **THEN** the tournament is deleted once
- *Verifies:* `deletingAsksFirstAndCancelKeepsTheTournament`, `confirmingTheDeleteDeletesOnce`

### Requirement: The tournament exports as an image and as a CSV

"Export image" SHALL share a PNG of the bracket, or of the standings table while a Swiss has no
bracket, with the tournament's name as subject; the picture SHALL be drawn and encoded off the main
thread, since a big bracket is a multi-megapixel bitmap. While an export runs, the image entries SHALL be
off and a second tap SHALL start nothing, since two exports would rewrite the one shared file while the first
share sheet has it open. "Export CSV" SHALL share a header and one row
per match with a player.

#### Scenario: exporting
- **WHEN** a knockout's image is exported **THEN** the share sheet opens with an `image/png` named for the tournament and the file is written
- **WHEN** a Swiss with no bracket is exported as an image **THEN** the share sheet opens with an `image/png`
- **WHEN** its CSV is exported **THEN** the share sheet opens with `text/csv` holding the header and a row per match drawn
- **WHEN** a picture is shared through `shareImage` with a drawing lambda **THEN** the lambda runs off the calling thread, and the PNG is fully encoded while the calling thread is held
- **WHEN** an image export is running and the entry is tapped again **THEN** the entry is disabled and nothing starts; **WHEN** it ends **THEN** the entry works again
- *Verifies:* `exportingTheImageSharesAPngOfTheBracket`, `aSwissWithNoBracketYetExportsItsStandingsAsAPng`,
  `exportingTheCsvSharesOneRowPerMatchDrawn`, `aSlowPictureIsDrawnAndEncodedOffTheCallingThread`,
  `theEncodingFinishesWhileTheCallingThreadIsHeld`, `aSecondTapWhileAnExportRunsDoesNothing`
