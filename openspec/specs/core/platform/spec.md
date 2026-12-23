# Capability: platform

What every app shares to keep a small JSON document and to receive a shared link or text.

- **Source:** `core/platform/` (`JsonStore`, `openPreferences`, `Sharing`, `LilloLinks`)
- **Verified by:** `core/platform/src/test/` (`JsonStoreTest`, `SharedTextTest`)

---

### Requirement: A JSON store starts from its default and reads back what it wrote

`JsonStore` SHALL start from the default value when nothing is stored, SHALL apply
successive updates in order and read them back, and `updateAndGet` SHALL apply the edit and
return the value the edit computed alongside the new state.

#### Scenario: the store
- **WHEN** a store with nothing saved is read **THEN** its state is the default
- **WHEN** "milk" and then "eggs" are appended by two updates **THEN** the state holds milk then eggs
- **WHEN** `updateAndGet` replaces the items with two and returns their count **THEN** it returns 2 and the state holds those two items
- **WHEN** a state is written, its store's DataStore is shut down, and a new one opens the same file **THEN** the new store reads that state
- *Verifies:* `startsFromTheDefault`, `anUpdateIsReadBack`,
  `updateAndGetReturnsWhatTheEditComputed`, `theStateSurvivesARestart`

### Requirement: A damaged file is set aside, never deleted

A DataStore file opened with `openPreferences` (every `JsonStore`) that cannot be parsed SHALL be
copied to `<file>.unreadable.N` beside it, without touching earlier ones, and the store SHALL
start from its default and keep what is written next. If it cannot be copied, reading SHALL fail
rather than overwrite it. A healthy file whose read fails once (the disk) SHALL keep its data.

Without this the app would crash on every start until its data is cleared.

#### Scenario: a file of zeros
- **WHEN** a store opens over a file of 64 zero bytes, with an earlier `.unreadable.1` beside it **THEN** it reads as the default, an update is read back, and `.unreadable.2` holds the 64 bytes
- **WHEN** the first read of a healthy file fails and the second does not **THEN** its data is read and kept
- **WHEN** a damaged file cannot be copied **THEN** reading fails and the file is as it was
- *Verifies:* `aDamagedFileIsSetAsideWholeAndTheStoreStartsAgain`, `aHealthyFileSurvivesAReadThatFailsOnce`,
  `aFileThatNeverReadsIsCopiedAsideAndTheStoreStartsEmpty`, `aFileThatCannotBeCopiedIsNeverOverwritten`

### Requirement: Shared text and opened links are told apart

`sharedText()` SHALL return the URL of a VIEW intent, the text of a plain-text SEND intent,
and nothing for a MAIN intent or no intent. It SHALL return nothing when the app is reopened from
Recents, where Android delivers the task's first intent again: its link was already taken, and
importing it twice would bring back something the user deleted since. An app that does not store
what a link brings SHALL be able to ask for it again (`againFromRecents`). `onSharedText` SHALL hand an activity
the text it was launched with and each one that arrives later, once: not again when it is recreated.

#### Scenario: what launched the app
- **WHEN** a VIEW intent for a t-page link arrives **THEN** the link is returned
- **WHEN** a SEND intent of `text/plain` carries "a pack" **THEN** "a pack" is returned
- **WHEN** the intent is MAIN or null **THEN** nothing is returned
- **WHEN** a VIEW intent arrives flagged as launched from Recents **THEN** nothing is returned, unless the app asks for it again
- **WHEN** an activity is launched by a link, gets another and then a plain launch **THEN** it takes the two links, once each; recreated with its saved state, none
- *Verifies:* `anActivityTakesEachLinkOnce`, `anOpenedLink`, `textSharedToTheApp`, `aPlainLaunchHasNothing`,
  `aLinkIsNotTakenAgainWhenTheAppIsReopenedFromRecents`
