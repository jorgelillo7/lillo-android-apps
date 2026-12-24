# La penúltima — Operations

Run from the **repo root** after `source scripts/env.sh`. Repo-wide commands and scripts:
[docs/operations.md](../../docs/operations.md).

Module path: `:apps:penultima:app` (the only one). Package: `com.jorgelillo.penultima` (minSdk 24).
The page it shows, its server and their commands are in lillorepo,
[`packages/penultima`](https://github.com/jorgelillo7/lillorepo/tree/master/packages/penultima).

## Develop

| Task | Command |
|---|---|
| Tests (links, launch and fallbacks, notices, screenshots) | `./gradlew :apps:penultima:app:testDebugUnitTest` |
| Screenshot tests | `./gradlew :apps:penultima:app:verifyRoborazziDebug` (re-record on purpose: `recordRoborazziDebug`) |
| Lint | `./gradlew :apps:penultima:app:lintDebug` |
| Install debug | `./gradlew :apps:penultima:app:installDebug` |
| Launch | `$ADB shell am start -n com.jorgelillo.penultima/.MainActivity` |
| Open a table's link | `$ADB shell am start -a android.intent.action.VIEW -d https://penultima.jorgelillo.workers.dev/m/<token>` |
| Smoke test (release build, emulator running) | `apps/penultima/tools/smoke_test.sh` |
| Regenerate the icon, splash and notification icon from the page's drawings | `.venv/bin/python apps/penultima/tools/generate_icon.py` (reads `~/Projects/lillorepo/packages/penultima`; `--page <folder>` for another checkout) |
| Store screenshots | emulator running: `apps/penultima/tools/capture_store_screenshots.sh` (`--foldables` for the foldable set alone; `CAPTURE_DEVICE=tablet` for the tablet set), check `store/raw*/`, then `.venv/bin/python apps/penultima/tools/generate_store_assets.py`. Each run opens one table on the live page |

UI test tags of the notices (usable with `scripts/tap-text.sh`): `notice_offline`,
`notice_no_browser`, `try_again`, `get_chrome`. The page has no tags: `tap-text.sh` finds its
buttons by their text or label ("Abrir mesa", "Voy a la barra").

The address is written twice, and `LaunchTest` fails if they differ: `WebPage.HOST` and
`res/values/web_page.xml` (which the manifest reads).

## The page and the app name each other

Chrome shows the page without its address bar, hands its notifications to the app and Android
opens `/m/…` links in the app only when both of these agree:

- the app names the page: `asset_statements` in `res/values/web_page.xml`;
- the page names the app and **the certificate that signed the installed build**:
  `https://penultima.jorgelillo.workers.dev/.well-known/assetlinks.json`, in lillorepo
  `packages/penultima/web/.well-known/assetlinks.json`.

An app from Play is signed by Google (Play App Signing), so the fingerprint that goes in that file
is the **app signing key's**: Play Console → the app → *Test and release* → *App integrity* →
*Play app signing* → *Settings* → "App signing key certificate" → SHA-256 certificate fingerprint.
The same page's *Digital Asset Links JSON* box has the whole file ready. Add it in lillorepo and
deploy the page (its README, "Android"). The upload key's fingerprint is not needed there: nobody
installs a build signed with it, except you by hand; add it too only to try such a build on a phone.

Until the file is live with the right fingerprint the app still works, as a browser tab with a
thin bar showing the address, and notifications are the browser's, not the app's.

Check after deploying (the phone asks Google, which reads the file; allow some minutes):

```bash
curl -s https://penultima.jorgelillo.workers.dev/.well-known/assetlinks.json
$ADB shell pm verify-app-links --re-verify com.jorgelillo.penultima
$ADB shell pm get-app-links com.jorgelillo.penultima      # penultima.jorgelillo.workers.dev: verified
```

## Checking a build on the emulator

A debug build, or a release build without the upload key, is signed with the debug key, which the
page does not name. To see it as an app from Play would look, tell the emulator's Chrome to skip
the check for this page, and Android to take the links:

```bash
$ADB shell "echo 'chrome --disable-fre --disable-digital-asset-link-verification-for-url=\"https://penultima.jorgelillo.workers.dev\"' > /data/local/tmp/chrome-command-line"
$ADB shell am force-stop com.android.chrome
$ADB shell pm set-app-links --package com.jorgelillo.penultima 1 penultima.jorgelillo.workers.dev
```

Undo: `$ADB shell rm /data/local/tmp/chrome-command-line`. On a real phone Chrome reads that file
only with *chrome://flags → Enable command line on non-rooted devices*.

What to look at by hand, since no test can (they need a second person and a real push):

1. The app opens the start page with no address bar and dark system bars.
2. Open a table, "Avísame de las rondas": the prompt says "Allow La penúltima to send you notifications?".
3. From another browser at the same table, "¡Otra ronda!": the notification says "La penúltima"
   and, in Settings → Apps → La penúltima → Notifications, there is a channel "Rondas".
4. Tap it with the app closed: the table opens in the app, on the round.
5. Airplane mode, open the app: "No connection"; turn it off and the page opens by itself.

## Release

In production since 24 December 2026. Releases follow the `release-android-app` skill.

Upload key (created 24 Dec 2026 with `scripts/new-upload-key.sh`, see [docs/signing.md](../../docs/signing.md)):

| | |
|---|---|
| File | `~/Projects/documentation/keys/penultima/upload-penultima.jks` (+ off-Mac backup) |
| Alias | `upload` |
| Serial | `1c0e8450e13d22e4` |
| SHA-256 | `DA:7B:A5:86:AB:E9:4D:F9:6D:41:DD:CE:25:12:A2:E7:C7:54:AF:E3:C7:3A:76:23:3E:D9:1F:2E:1F:1F:D2:F3` |

Google signs what the phones install with the **Play app signing** key, the one in the page's
`assetlinks.json` (lillorepo, `packages/penultima`), SHA-256
`57:8C:5A:50:02:7F:BC:0B:48:1C:20:A2:29:65:AE:C5:E8:54:4C:1A:60:FF:69:CB:A2:87:1E:2E:D5:F6:0F:CA`.

```bash
./gradlew :apps:penultima:app:bundleRelease
apps/penultima/tools/smoke_test.sh
scripts/verify-bundle.sh apps/penultima/app/build/outputs/bundle/release/app-release.aab
```

The bundle's baseline profile is the libraries' own; the app has none to generate.

Publish from CI: `gh workflow run release.yml -f app=penultima -f action=upload -f track=internal`
(then `-f action=promote -f track=production -f listing=true -f draft=true` the first time); the
`release-android-app` skill / [docs/publishing-on-google-play.md](../../docs/publishing-on-google-play.md)
have the details. Foldable screenshots (`store/foldable/<locale>/`) are uploaded by hand.

### Play Console answers

Create the app: name "La penúltima: rondas de bar", default language Spanish (Spain), **App**, **Free**.

| Question | Answer |
|---|---|
| Category | App · Food & Drink (or Lifestyle). Tags: none needed |
| Contact details | The developer account's e-mail, as the other apps |
| Privacy policy | `https://jorgelillo7.github.io/privacy/penultima/` |
| App access | All functionality is available without special access (no login) |
| Ads | No, the app contains no ads |
| Target audience | **18 and over** only. Not designed for children; no appeal to children question applies |
| News app, COVID-19, government, health | No |
| Financial features | My app doesn't provide any financial features (it adds up what friends say they paid; it moves no money) |
| Advertising ID | No |
| Permissions | POST_NOTIFICATIONS (the round notifications, asked when "Avísame de las rondas" is tapped), ACCESS_NETWORK_STATE (the "No connection" notice). No INTERNET: the browser loads the page |

**Content rating** (IARC questionnaire). Category: *Utility, Productivity, Communication or Other*.

| Question | Answer |
|---|---|
| Violence, fear, sexuality, gambling, crude language | No |
| Controlled substances: references to or depictions of alcohol, tobacco or drugs | **Yes, alcohol**: the app is for ordering rounds at a bar; it names and draws beer, wine, vermouth and mixed drinks. No tobacco, no drugs. It does not sell alcohol, has no drinking games and does not reward drinking more |
| Does the app let users interact or exchange content? | **Yes**: the people at a table (whoever has its link) see each other's names and the drink names they type (free text, at most 20 and 32 characters). No messages, pictures or public content |
| Does the app share the user's location with other users? | No |
| Does the app allow users to buy digital goods? | No |
| Is it a web browser or a search engine? | No |

Expect a rating above "for everyone" because of the alcohol; that is the right one.

**Data safety.** The page stores what the friends type, on the developer's server (Cloudflare), so
the answer is not "no data":

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **Yes** |
| Is all of the user data collected by your app encrypted in transit? | Yes (HTTPS only) |
| Do you provide a way for users to request that their data is deleted? | No account exists; choose the option that says data is **deleted automatically** (a table is deleted after 14 days without changes, or 90 if a round is unpaid, somebody owes money or a pot is open; there is no earlier deletion, and the privacy page says so) |
| Account creation | The app does not let users create an account |

Data types, each **collected**, **not shared**, **not processed ephemerally**, **required**, purpose
**App functionality** only:

| Play's data type | What it is here |
|---|---|
| Personal info → Name | The name or nickname typed to sit at a table |
| Financial info → Other financial info | What each round cost and who paid it, typed by the friends; what each one put into the pot and who keeps it; who has settled with whom |
| App activity → Other user-generated content | The drinks each one ordered, free-text drink names included |
| Device or other IDs | The push address the browser gives for the notifications (only with "Avísame de las rondas"), and a random id in a cookie that remembers which seat is this browser's (stored as a hash) |

Not collected: location, contacts, e-mail, phone number, photos, files, messages, health, browsing
history, diagnostics, advertising id. No analytics and no third-party SDK. The push address is used
through the browser's own push service (Google's for Chrome) to deliver the notification. The push
carries no text: it is empty, signed with the site's key, and the phone then asks the table who
called the round, so nothing about the table reaches the push service; that is a service provider,
not sharing.

If the page starts storing something else, these answers and the privacy page change with it.
