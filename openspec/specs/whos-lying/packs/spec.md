# Capability: packs

The word packs the game draws from: 21 built-in packs per language, dated seasonal packs, the user's own, and
sharing a pack by link, with a picker that avoids repeating words.

- **Source:** `apps/whos-lying/domain/` (word picker, pack parsing, `PackShare`),
  `apps/whos-lying/app/` (`GameViewModel` pack handling),
  `core/sharelink` (the link and QR limits)
- **Verified by:** `apps/whos-lying/domain/src/test/` (`GameTest`, `PackShareTest`, `SeasonalPacksTest`),
  `apps/whos-lying/app/src/test/` (`GameViewModelTest`, `RoundScreensScreenshotTest`, `PackEditScreenTest`,
  `PackLinkFlowTest`)

---

### Requirement: Words do not repeat until most were played

The picker SHALL avoid recently played words: with 100 words in the chosen packs, none
repeats over the first 90 games, leaving 10 unplayed (`FRESH_SHARE` = 10 % of the pool
kept fresh), and afterwards the oldest words come back first, never one of the 89 most
recent. Recent words are remembered up to `RECENT_MEMORY` = 3000. Choosing packs SHALL
keep the subset chosen, ignoring unknown ids, and choosing every built-in pack SHALL be
stored as "all" (an empty set).

A repeated word in the first rounds would be the one complaint players make.

#### Scenario: the picker
- **WHEN** a pack of two words has one of them recent **THEN** the other is picked
- **WHEN** 90 games are played from a pool of 100 **THEN** no word repeats and 10 of 100 are unplayed; the next 50 games never pick one of the 89 most recent
- **WHEN** one pack and an unknown id are chosen **THEN** only the known pack is kept; choosing all built-in packs stores the empty set
- **WHEN** a game starts with 3000 words already remembered **THEN** its word comes first and the oldest is forgotten, leaving 3000
- *Verifies:* `pickerAvoidsRecentWords`, `noWordRepeatsUntilAlmostAllWerePlayed`,
  `choosingPacksKeepsASubsetAndEveryPackMeansAll`, `playedWordsAreRememberedUpToTheLimit`

### Requirement: A word can have several similar words, and the built-in packs are well formed

A pack line SHALL be `word / similar / similar…`, similar words optional: duplicates and
a repeat of the word itself are dropped, blank lines ignored, and a line can be written
back. The impostor SHALL get one of the similar words, varying with the seed. Each
language SHALL have 21 built-in packs with unique ids, at least 30 words per pack, exactly
two similar words per word (never equal to it once normalised), no repeated words, and the
same packs in the same order in both languages. An imported text with no pack SHALL import
as nothing.

#### Scenario: parsing and built-ins
- **WHEN** `"Playa / Piscina / lago / Playa"`, a blank line, `"  Cine  "` and `"playa / Mar"` are parsed **THEN** the entries are Playa with Piscina and lago, and Cine, and the line writes back as `Playa / Piscina / lago`
- **WHEN** 60 seeded Mysterious games are dealt for a word with three similar words **THEN** the impostor's word takes each of the three at some point
- **WHEN** the built-in packs are checked in Spanish and English **THEN** the rules above hold
- **WHEN** text without a pack is imported **THEN** the result is null
- *Verifies:* `parsesSeveralSimilarWordsPerLine`, `impostorGetsOneOfSeveralSimilarWords`,
  `builtInPacksAreWellFormed`, `importPackIgnoresTextWithoutAPack`

### Requirement: Seasonal packs ship in the app and are offered only in their season

A seasonal pack (`SeasonalPacks`) SHALL be offered only on the days of its season, ends included,
read from the day the app opened: the Christmas pack (`SeasonalPacks.CHRISTMAS`) from 1 December to
6 January. In season it SHALL come first among the built-in packs, in both languages, with a "new"
tag on its tile and row and on the home's Packs shortcut, and a note on the home (its name, words
and last day) wherever the home has room for it. Out of season it SHALL not be offered at all, and
a stored choice of only seasonal packs SHALL play every pack, and the pack picker SHALL open on every
pack, not on a count of packs it no longer shows. A seasonal pack SHALL follow the
built-in rules (at least 30 words, two similar words each) and repeat no word of a built-in pack.
No server is involved: the packs and their dates ship in the app.

Packs are the content; a dated pack gives a group a reason to open the app again in its season.

#### Scenario: the Christmas pack
- **WHEN** the packs are asked for on 1 and 24 December, 1 and 6 January **THEN** the Christmas pack is offered; on 30 November, 7 January, in July and on 29 February it is not
- **WHEN** a season within one year is checked **THEN** both ends are in it and the next day is not
- **WHEN** the seasonal packs are checked in Spanish and English **THEN** they are well formed, share ids and seasons, and repeat no built-in word
- **WHEN** the app opens on 20 December **THEN** the Christmas pack is first of 22 built-in packs; on 7 January there are the 21, and a choice of only the Christmas pack plays all of them
- **WHEN** the pack picker opens after the season on a choice of only the Christmas pack **THEN** it reads "All packs" and Continue keeps every pack
- **WHEN** the home and the pack picker are shown in December **THEN** the home's note reads "Christmas pack", "32 words · until January 6", and the tile has its "new" tag; on a landscape phone the note gives way to the tag on the Packs shortcut
- *Verifies:* `theChristmasPackIsOfferedFromDecemberToEpiphany`, `aSeasonWithinOneYearHasBothEnds`,
  `seasonalPacksAreWellFormedAndRepeatNoBuiltInWord`, `theChristmasPackIsOfferedFirstOnlyInItsSeason`,
  `homeInDecember`, `packPickerInDecember`, `homeWithGroupInDecemberLandscape`,
  `homeFirstLaunchInDecemberLandscape`, `aChoiceOfPacksNoLongerOfferedOpensWithEveryPack`

### Requirement: A pack travels in a short link

A pack SHALL be shareable as a link `https://jorgelillo7.github.io/p/#1…` shorter than 300
characters, read back equal even from a chat message that holds it. A link SHALL be
ignored when its pack has fewer than `PackShare.MIN_WORDS` = 3 words, a blank name, when
it belongs to another page (the tournaments page), or when the text is not a link. A pack
SHALL be offered for sending only when this app reads its own link back; otherwise the share
sheet SHALL say it is too big (at most `PackShare.MAX_WORDS` words, short texts) and offer
neither the link nor a QR code. An imported pack SHALL get the pack editor's rules
(`WordPacks.tidy`): no blank similar word, never the word as its own similar word, no blank or
repeated word; the count of words is checked after that. Links already shared SHALL keep reading.

#### Scenario: sharing
- **WHEN** a pack is shared **THEN** the link starts with the p-page prefix, is under 300 characters and the pack is read back from a message containing it
- **WHEN** a link holds two words or a blank name, points at the tournaments page, or the text is "hola" **THEN** nothing is read
- **WHEN** any built-in pack is shared **THEN** its link fits `PackShare.QR_MAX_CHARS`, so the share sheet shows its QR code
- **WHEN** a pack with the most words a link may carry (500) is shared **THEN** its link is over the QR limit (the sheet offers the link alone) and still reads back whole
- **WHEN** a pack has 501 words, a 41-character name, or so many long words and decoys that its code passes the codec's limit **THEN** no link is offered and the share sheet shows the too-big note, with no send button and no QR; every built-in pack and a 500-word pack can be sent
- **WHEN** a link is imported **THEN** the pack gets a new id of its own each time, so a link never replaces a saved pack
- **WHEN** a link in the format phones already send is read **THEN** its pack and similar words read back as written
- **WHEN** a hand-made link carries blank similar words, the word as its own similar word or a padded word **THEN** they are dropped and the word trimmed; a link left with fewer than three words is refused
- **WHEN** a link carries more than 500 words, a word over 60 characters, a name over 40 or more than 10 similar words **THEN** it is refused; every built-in pack in both languages is accepted
- *Verifies:* `aPackTravelsInAShortLink`, `unplayableOrForeignLinksAreIgnored`, `builtInPacksFitInAQrCode`,
  `anImportedPackGetsAnIdOfItsOwn`, `aPackLargerThanTheAppMakesIsRefused`, `everyBuiltInPackFitsTheLimits`,
  `aFullPackTravelsByLinkOnly`, `onlyAPackTheOtherPhoneAcceptsCanBeSent`, `packShareTooBig`,
  `packShareTooBigLandscape`, `aSendablePackOffersItsLinkAndQr`, `packShareSendableLandscape`,
  `aLinkInTheSharedFormatStillReads`,
  `importedSimilarWordsFollowTheEditorsRules`

### Requirement: A group keeps packs of its own

From Packs a group SHALL make a pack of its own, copy a built-in one to edit (the built-in one stays),
edit and delete its own, and import one from a pasted link or code; the editor SHALL ask for a name
and at least `PackShare.MIN_WORDS` words, the same minimum a link needs. The name SHALL
stop at the 40 characters a link takes, a pack SHALL carry the one emoji its owner types beside it (📝 when none), and the editor SHALL say so when a word is too long to be shared (over 60).
Deleting a pack, and leaving the editor with changes not saved, SHALL ask first. Deleting a pack SHALL drop it
from the packs chosen for the next games. A pack link opened from a chat SHALL open the app, save the
pack under an id of its own and show the packs. Since links arrive unasked, an import of a pack already
saved with the same name and words SHALL save nothing new, and once the group keeps
`GameViewModel.MAX_CUSTOM_PACKS` = 100 packs an import SHALL save nothing and say the group already
has 100 packs and must delete one to add another, not that the link is not a pack.

A group's own words (the class, the office, the family) make the game theirs.

#### Scenario: own packs
- **WHEN** a pack is made, a built-in one copied, the made one renamed, then deleted while chosen with a built-in one **THEN** both are saved as the group's own beside every built-in pack, the rename replaces it, and the delete leaves the copy and only the built-in pack chosen
- **WHEN** a pack link is opened from a chat **THEN** the app opens on the packs, which list it, and it is saved with its words as one of the group's own
- **WHEN** a pack that came from a link is deleted and the app is then recreated, or reopened from Recents with that link **THEN** it does not come back, and the next link is imported as ever
- **WHEN** one link is imported twice, and a new one when 100 packs are kept **THEN** one pack is saved and the second import returns it; the new one is refused as over the cap (`PackImport.Full`) and nothing is saved
- **WHEN** text without a pack is imported **THEN** it is refused as not a pack (`PackImport.NotAPack`), the other message
- **WHEN** "Delete pack" is tapped, or back pressed with words typed, and the question cancelled **THEN** nothing is lost; confirmed **THEN** the pack is deleted, or the editor closes
- **WHEN** a longer name and a word of 61 characters are typed **THEN** the name stops at the limit and the help line says that word keeps the pack from being shared
- **WHEN** the confirm button is tapped twice **THEN** the pack is deleted once and one screen is left
- **WHEN** an emoji is typed next to the one there **THEN** it takes its place, whole even when it is made of several; left empty, the pack is saved with 📝
- *Verifies:* `aPackKeepsTheEmojiItsOwnerTypes`, `theEmojiFieldHoldsOneWholeCharacter`, `deletingAPackAsksFirst`, `aDoubleTapOnDeleteDeletesOnce`, `backWithWordsTypedAsksBeforeDroppingThem`,
  `aNameStopsAtTheLongestALinkTakesAndALongWordIsPointedOut`, `ownPacksAreSavedCopiedAndDeleted`, `aPackLinkOpenedFromAChatIsSavedAndShown`,
  `aDeletedPackStaysDeletedWhenTheAppIsRecreated`, `aLinkIsNotImportedAgainFromRecents`,
  `importsSkipARepeatAndStopAtTheCap`, `importPackIgnoresTextWithoutAPack`
