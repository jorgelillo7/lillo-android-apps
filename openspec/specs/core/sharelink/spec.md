# Capability: sharelink

A small payload (a word pack, a tournament, a challenge) travels inside a link or QR code
with no server: the data is after the `#`, compressed.

- **Source:** `core/sharelink/` (`ShareLink`)
- **Verified by:** `core/sharelink/src/test/` (`ShareLinkTest`)

---

### Requirement: Content round-trips through every form and is compressed

A payload SHALL round-trip through its code, its link, a message holding the link (with
emoji around it), the bare code, and the website's `?d=` form. A repetitive payload SHALL
yield a link shorter than 300 characters. Empty text, text that is not base64, a code with
its last 10 characters dropped, a link to another site, a link of another path, and a `?d=`
form with a broken escape (`%zz`, a trailing `%`) SHALL read as nothing.

#### Scenario: links
- **WHEN** a payload is encoded **THEN** its code, link, message with the link, bare code and `?d=` website form all decode to it
- **WHEN** the payload is repetitive **THEN** its link is under 300 characters
- **WHEN** the text is empty, `1notbase64!!`, a truncated code, an `example.com` link, a link made for another path, or a `?d=` form with a broken escape **THEN** the result is null, never an exception
- *Verifies:* `roundTripsThroughEveryForm`, `compressesRepetitiveContent`,
  `garbageAndOtherPagesAreNull`

### Requirement: The app's own check decides what a link may hold

An app SHALL be able to give its check of a payload: what it refuses SHALL read as nothing from every
form, and what it tidies SHALL read tidied. A link SHALL be offered to send only when this same app
would read it back, since the other phone runs the same check. What an app's links hold is in its own
spec, with links of released versions pinned: tournaments (`linksTheReleasedAppMadeStillDecodeIdentically`),
packs (`aLinkInTheSharedFormatStillReads`) and challenges (`linksAlreadySharedStillRead`).

#### Scenario: a check
- **WHEN** a payload the check refuses is decoded, or read from its link **THEN** the result is null, and there is no link to send; one it tidies reads tidied
- **WHEN** a payload is too long for the other phone to read **THEN** there is no link to send
- *Verifies:* `theAppsCheckDecidesWhatALinkMayHold`
