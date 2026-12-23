# Capability: designsystem

The shared Compose pieces. Only the logic that is not drawing is specified; the look is
frozen by screenshot tests.

- **Source:** `core/designsystem/` (`Avatar`, `LilloTheme`)
- **Verified by:** `core/designsystem/src/test/` (`AvatarInitialTest`, `BehaviourTest`,
  `CatalogueScreenshotTest`, `AboutSheetScreenshotTest`, `LookBackupTest`)

---

### Requirement: An avatar shows one whole character

The initial SHALL be the first character of the trimmed name upper-cased (including
accented letters and ñ), a question mark for an empty or blank name, and a whole emoji
(a ZWJ sequence or a flag included), never half of one.

#### Scenario: initials
- **WHEN** "ana", "  álvaro" and "ñoño" are given **THEN** the initials are "A", "Á" and "Ñ"
- **WHEN** the name is empty or spaces **THEN** the initial is "?"
- **WHEN** the names start with 🦁, the cook emoji sequence or the Spanish flag **THEN** the whole emoji is returned
- *Verifies:* `aLetterUpperCased`, `aBlankNameIsAQuestionMark`,
  `aWholeEmojiNeverHalfOfOne`

### Requirement: Motion honours "Remove animations"; About, language and import do what they say

`animationsEnabled()` SHALL be false when the phone's animator duration scale is 0 and true
otherwise, and `ConfettiBurst` and `ConfettiRain` SHALL draw nothing while it is false. The
About sheet SHALL open the privacy policy, SHALL offer "Rate" only when the app has a Play
Store link, and SHALL offer the language choice; the language dialog SHALL set the app's
language, or clear it back to the phone's, and close. `LilloPasteLinkDialog` SHALL offer
"Import" only once something is pasted and SHALL hand over the pasted text as it is.

#### Scenario: behaviour
- **WHEN** "Remove animations" is on, or off **THEN** `animationsEnabled()` is false, or true
- **WHEN** a burst and a rain of confetti start with "Remove animations" on **THEN** neither is drawn; with it off both are
- **WHEN** the About sheet of an unpublished app is shown and "Privacy" is tapped **THEN** there is no "Rate", the language button is there, and the privacy URL is opened; a published app's "Rate" opens its Play Store link
- **WHEN** an app's About sheet is shown with version name "1.2" **THEN** it reads "Version 1.2", "Rate on Google Play" and "Privacy policy", core's texts in every app
- **WHEN** a test taps a tag that is on screen, and one that never shows up **THEN** the first is tapped, and the second fails naming the tag and listing what was on screen (`tapTag`, core/screenshot-testing)
- **WHEN** the paste-link dialog is empty, and then a chat message with a link is pasted and "Import" tapped **THEN** "Import" is off, and then the whole pasted text is imported
- **WHEN** "Español" and then "System" are picked in the language dialog **THEN** the app's locales are `es` and then empty, and the dialog closes
- *Verifies:* `animationsFollowThePhonesSetting`, `animationsAreOnByDefault`,
  `noConfettiWithAnimationsRemoved`, `confettiWithAnimationsOn`,
  `theAboutSheetOpensThePrivacyPolicyAndRatesOnlyOncePublished`, `aPublishedAppOffersToRateIt`,
  `theAboutSheetLabelsItsVersionRateAndPrivacyWithCoresTexts`,
  `thePasteLinkDialogImportsWhatWasPastedOnceThereIsSomething`,
  `tapTagTapsATaggedNodeAndOtherwiseSaysWhatWasOnScreen`,
  `theLanguageDialogSetsTheAppsLanguageOrGoesBackToThePhones`

### Requirement: A link no app can open says so

A tap on a web link (`rememberLinkOpener`: About, the advent's songs, whos-lying's word report and
rating) SHALL show "No app on this phone can open the link" when no app can take it, never crash:
a child's restricted profile may have no browser.

#### Scenario: no browser
- **WHEN** "Privacy" is tapped and no app can open it **THEN** the message shows and the app goes on
- **WHEN** Compose's own link handler is given a link no app can open **THEN** it throws, which is what is caught
- *Verifies:* `aLinkNoAppCanOpenSaysSoInsteadOfCrashing`,
  `composesLinkHandlerThrowsWhenNoAppCanOpenALink`

### Requirement: A short page keeps its header's actions

On a short screen (landscape, handhelds), a `LilloPage` with `sideActionsWhenShort` and no
title or back button drops its header so the content keeps the full height; the header's
actions (About, sound) SHALL then sit at the top of the side column, never vanish. slipper's
and league-cards' About could not be reached in landscape before.

#### Scenario: the side column
- **WHEN** a title-less page with side actions is shown on a landscape phone **THEN** both its header action and its bottom action are on screen
- *Verifies:* `aShortPageWithoutHeaderKeepsItsActionsInTheSideColumn`

### Requirement: A page keeps what it holds when the phone is folded or turned

A `LilloPage` SHALL draw its content from one place in the code whatever its shape (side column, bottom
bar, readable width), so what the content saves, such as a scroll or a half-typed text, is found again when
the phone is turned, folded or unfolded (Play's adaptive quality Tier 3, `Config_Changes`). `FoldTester`
(`:core:screenshot-testing`) does the folding in tests; `FoldableQualifiers` are the screens captured.

#### Scenario: folded, unfolded and turned
- **WHEN** a scrolled page with side actions goes from the outer screen upright to sideways, to a square inner screen and back **THEN** its scroll is the same each time
- *Verifies:* `aPageKeepsItsScrollWhenThePhoneIsFoldedOrTurned`

### Requirement: Every row of the About sheet is reachable on a short screen

The About sheet (and any `LilloSheet`) SHALL open fully expanded and scroll its content, so on a
landscape phone or a 16:9 handheld the look choice (with its labels whole), the language, "Rate"
and the privacy link can all be reached, even under an app's extra block such as the widget card.
On a short screen the icon sits beside the name to save height. Before, the sheet opened half
expanded without scrolling and cut everything after the description or the look choice.

#### Scenario: a landscape phone
- **WHEN** the About sheet of a published app with a tall extra block is shown on a landscape phone **THEN** the look's "Dark" segment (at least 40dp tall), the language, "Rate" and "Privacy" can each be scrolled to and are displayed, and "Privacy" opens its link
- *Verifies:* `everyAboutRowIsReachableOnAShortScreen`

### Requirement: The chosen look travels to a new phone

The light/dark choice (`LilloThemeModes`, shared preferences `lillo_theme`) SHALL be in both of
core/platform's backup rule files, next to `files/datastore/`: Android 12+ cloud backup and
device transfer, and the older full backup.

#### Scenario: backup rules
- **WHEN** the backup rule files are read **THEN** each of cloud backup, device transfer and the older full backup includes `lillo_theme.xml` and `datastore/`
- *Verifies:* `theLookChoiceIsInEveryBackup`

### Requirement: Leaving something unsaved asks first

`rememberLeaveGuard` SHALL ask before the system's back or a screen's own way out leaves a screen
with something to lose, SHALL stay on "Cancel" and go where that way out goes on confirm, and SHALL
not ask when there is nothing to lose. The question SHALL be a `LilloConfirmDialog`, the one dialog
every app uses before something that cannot be undone.

#### Scenario: leaving
- **WHEN** back is pressed with changes made and "Cancel" tapped **THEN** the screen stays; **WHEN** "Discard" is tapped, after back or after the screen's own close **THEN** it leaves by that way
- **WHEN** nothing was changed **THEN** it leaves at once
- **WHEN** the confirm button is tapped twice **THEN** it leaves once
- *Verifies:* `leavingWithSomethingToLoseAsksFirst`, `aDoubleTapOnDiscardLeavesOnce`

### Requirement: A screen can keep the phone awake

`KeepScreenOn` SHALL keep the phone from going to sleep while it is asked to, and no longer.

#### Scenario: awake
- **WHEN** it is on **THEN** the window keeps the screen on; **WHEN** it is turned off **THEN** the phone may sleep again
- *Verifies:* `theScreenStaysOnOnlyWhileAsked`
