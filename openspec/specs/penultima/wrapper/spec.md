# Capability: wrapper

The Android app of La penúltima shows its web page full screen through the phone's browser (a
Trusted Web Activity), takes the page's table links, shows the page's notifications as its own,
and says what is wrong when the page cannot be shown. What the page does (tables, rounds, the
bill) is specified where it lives: lillorepo, `packages/penultima`.

- **Source:** `apps/penultima/app/` (`WebPage`, `MainActivity`, `NoticeActivity`, `RoundsService`,
  the manifest)
- **Verified by:** `apps/penultima/app/src/test/` (`WebPageTest`, `LaunchTest`, `NoticeFlowTest`,
  the screenshot tests) and `apps/penultima/tools/smoke_test.sh` on the release build

---

### Requirement: The app opens the page's addresses and no other

The app SHALL open a table's link as that table only when the link is exactly
`https://penultima.jorgelillo.workers.dev/m/<22 characters of a token>`, dropping any query or
fragment, and SHALL open the start page for anything else it is handed: no link, another
address of the site, another site, another scheme, a port or user information. The manifest
SHALL take only the start page and `/m/` links of that host, as verified App Links.

The browser shows whatever address the app gives it without an address bar, so an address made
up by another app must never get that far.

#### Scenario: links
- **WHEN** the app is opened with a table's link **THEN** it opens that table
- **WHEN** the link carries a query or a fragment after the token **THEN** they are left out
- **WHEN** it is opened from its icon, or with the start page's link **THEN** it opens the start page
- **WHEN** it is handed another address of the site, a token of another length, another host, `http`, a port or user information **THEN** it opens the start page
- **WHEN** the manifest is read **THEN** its links are `https`, that host, the path `/` and the prefix `/m/`, verified, and the address in the manifest is the one the code checks
- *Verifies:* `a table's link opens that table`, `what follows a table's token is left out`,
  `no link and the start page's own link open the start page`,
  `any other address of the site opens the start page`,
  `a link to anywhere else opens the start page`,
  `a link to another address of the site opens the start page`,
  `the app takes the start page and table links, and no other address`,
  `the start page is the one address written in two places`

### Requirement: A notice when the page cannot be shown

With no connection the app SHALL show a notice saying so instead of the browser's error page,
keep the link it was opened with, and open it when the connection is back, by itself or on "Try
again". With no browser on the phone it SHALL say that one is missing, show the page's address
and offer Chrome when the phone has an app store. With a browser that cannot show the page full
screen it SHALL open the page in that browser. A failed check of the page by the browser SHALL
never close the app.

#### Scenario: no connection
- **WHEN** the phone has no network with internet **THEN** the notice shows and the link is kept for later
- **WHEN** "Try again" is tapped with the connection back **THEN** the launcher opens the kept table
- *Verifies:* `with no connection it says so and keeps the link`,
  `without a connection the notice keeps the table to open`

#### Scenario: no browser
- **WHEN** no browser is installed **THEN** the notice says what is missing
- **WHEN** "Try again" is tapped **THEN** the launcher runs again with the start page
- **WHEN** a browser exists that cannot run a Trusted Web Activity **THEN** the page opens in it
- *Verifies:* `with no browser at all it says what is missing`,
  `with no browser the notice shows, and trying again goes back to the launcher with the start page`,
  `a browser that cannot run it full screen opens the page itself`

### Requirement: The page's notifications are the app's

The app SHALL declare the service a browser hands the page's notifications to, with its own
small icon, so that they appear under the app's name, in its channel "Rondas", and the
permission is asked for the app.

#### Scenario: the service
- **WHEN** the manifest is read **THEN** the service answers the browser's action and carries the app's small icon
- *Verifies:* `the notification service is the one the browser looks for, with the app's icon`

#### Scenario: on a phone
- **WHEN** somebody calls a round at a table whose notifications this phone asked for **THEN** the notification is the app's, and tapping it opens the table in the app
- **GAP:** needs a browser, the live page and a push; checked by hand (`apps/penultima/OPERATIONS.md`, "Checking a build on the emulator")
