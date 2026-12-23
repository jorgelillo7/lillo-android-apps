# Publishing an app on Google Play

Checklist distilled from relaunching Christmas Countdown in 2026. Follow it top to bottom for a new
app; for an update, jump to [6. Release](#6-release).

## 0. Developer account (once)

- [ ] Personal account, **identity verified** (Play Console → Account details).
- [ ] Log in at least once a year and publish something: inactive accounts get closed and their
      apps removed. Recovering it needs a support ticket.
- [ ] Developer profile (Play Console → Developer page): icon 512×512, header 4096×2304,
      promotional text ≤ 140 chars. Assets: [`branding/developer-profile/`](../branding/developer-profile).
- [ ] **Android developer verification** (2026+): each package name must be registered to the
      verified identity. Apps distributed on Google Play are registered by Play itself (none of
      ours needed a step); act only if Play Console raises a task. Then: Android developer
      verification → Register package name. For an app using Play App Signing, register the
      **app signing key** fingerprint (Protected with Play → Manage Play app signing), not the
      upload key. Proving ownership may need an APK signed by that key with
      a token file in `assets/adi-registration.properties`.

## 1. Package name and signing (once per app)

- [ ] Choose `applicationId` (`com.jorgelillo.<app>`). **It can never change.**
- [ ] Create the **upload key** and `apps/<app>/keystore.properties`: run
      `scripts/new-upload-key.sh <app>` in your own terminal and follow [signing.md](signing.md)
      (password manager + off-Mac backup of the `.jks`).
- [ ] Use **Play App Signing** (default): Google keeps the app signing key; you only hold the upload key.
- [ ] Lost upload key? See [signing.md](signing.md#lost-key-or-forgotten-password).

## 2. Build the release

```bash
source scripts/env.sh
./gradlew test :apps:<app>:app:lintDebug :apps:<app>:app:bundleRelease
apps/<app>/tools/smoke_test.sh            # release build on the emulator (R8 only runs here)
scripts/verify-bundle.sh apps/<app>/app/build/outputs/bundle/release/app-release.aab
```

- [ ] `versionCode` higher than anything uploaded before (Play Console → App bundle explorer).
- [ ] Signing certificate matches the upload key (`verify-bundle.sh` prints it).
- [ ] targetSdk meets the current requirement (API 36 since 31 Aug 2026):
      https://developer.android.com/google/play/requirements/target-sdk

## 3. Privacy policy

- [ ] Add `privacy/<app>/index.html` to the site repo `jorgelillo7/jorgelillo7.github.io`
      (copy the Christmas Countdown one). URL: `https://jorgelillo7.github.io/privacy/<app>/`.
- [ ] Also link it from inside the app (About screen).
- [ ] Never host it in the app's own repo: renaming the repo would break the URL.

## 4. App content declarations (Policy → App content)

| Declaration | Answer for a no-data, no-ads app |
|---|---|
| Privacy policy | The URL above |
| Ads | No ads |
| App access | All functionality available without special access |
| Content rating | Questionnaire: utility/other, "No" to everything |
| Target audience | 13+ (avoids the Families policy unless the app is for children) |
| Data safety | Does not collect or share data |
| Advertising ID | No |
| Government apps | No |
| Financial features | My app doesn't provide financial features |
| Health apps | My app doesn't have health features |

Check the merged release manifest for permissions before answering Data safety
(`verify-bundle.sh` lists them). Libraries add some (WorkManager adds WAKE_LOCK, etc.).

## 5. Store listing (Grow users → Store presence → Main store listing)

Everything is tracked in `apps/<app>/app/src/main/play/` (the [Gradle Play Publisher](https://github.com/Triple-T/gradle-play-publisher)
layout) and uploaded from the terminal with `publishListing` (§6):

| Field | File (under `listings/<locale>/`) | Limit |
|---|---|---|
| App name | `title.txt` | 30 |
| Short description | `short-description.txt` | 80 |
| Full description | `full-description.txt` | 4000 |
| Icon | `graphics/icon/icon.png` | 512×512 |
| Feature graphic | `graphics/feature-graphic/feature-graphic.png` | 1024×500 |
| Phone screenshots | `graphics/phone-screenshots/01..NN.png` | 2–8, ≥1080 px for promotion |
| Foldable screenshots | `store/foldable/<locale>/01..NN.png` in the app's folder, not under `listings/`: uploaded by hand | 3–8, 960–3840 px a side, 8 MB each |
| Release notes (this version) | `../../release-notes/<locale>/default.txt` | 500 |

The graphics are generated (`tools/generate_store_assets.py`, §2 of the app's OPERATIONS.md); the
history of past notes is `apps/<app>/release-notes.md` plus git.

**Foldable screenshots** ([Play help](https://support.google.com/googleplay/android-developer/answer/9866151)):
required from April 2027 to publish an app or change its listing. At least three, one per shape, no
other ratio taken:

| Shape | App | Game (upright or sideways, the way it is mainly played) | Size we draw |
|---|---|---|---|
| Square inner screen | 1:1 | 1:1 | 2106×2106 |
| Wide inner screen, open | 4:3 | 3:4 or 4:3 | app 2688×2016 · game 2016×2688 |
| Its outer screen, folded | 10:16 | 10:16 or 16:10 | 1260×2016 |

An app also needs 2 phone screenshots, a game 1. Google's publishing API has no foldable images (nor
has Gradle Play Publisher), so `publishListing` and the Release workflow leave them out: they
wait in `store/foldable/` until the API takes them (`PENDING.md`). The way by hand is Play Console,
Grow → Store presence → Store listings, Foldable, once per language.

- [ ] **Don't publish a listing describing features the live version doesn't have** (misrepresentation).
      Ship the listing together with the release that adds them.

## 6. Release

### Publishing from the terminal (once: a service account)

One Google Cloud service account publishes every app of the developer account:

1. Google Cloud Console → a project (any) → *APIs & Services* → enable **Google Play Android Developer API**.
2. *IAM & Admin → Service accounts* → create one (e.g. `play-publisher`) → *Keys* → add a JSON key.
3. Save it **outside the repo**: `~/.config/lillo-android-apps/play-service-account.json`
   (`chmod 600`; or pass `-Pplay.credentials=<path>`, or the `ANDROID_PUBLISHER_CREDENTIALS` env var).
4. Play Console → *Users and permissions* → *Invite new users* → the service account's e-mail →
   app permissions for the apps (*Release to testing tracks*, *Release to production*, *Manage
   store presence*) → invite. It can take a few minutes to work.
5. A brand-new app is created in Play Console by hand (the API can't), and so are the App content
   forms (§4); its first bundle then goes through the Release workflow like every later one (the first
   open testing or production release with `-f draft=true`).

### From CI: the Release workflow (once: secrets)

Every later release can go out without opening Play Console: **Actions → Release → Run workflow**
(also from the GitHub mobile app), or `gh workflow run release.yml -f app=<app> …`. It builds the
signed bundle from `master`, checks it (`scripts/verify-bundle.sh`), publishes with Gradle Play
Publisher and tags the commit `<app>/v<versionCode>`.

| Choose | What happens |
|---|---|
| `upload` + `internal` | the usual first step: install it from the opt-in link and try it |
| `promote` + `beta` | open testing: moves that same bundle to the public test, which anyone joins from the store or the opt-in link once Google has reviewed it. No approval in GitHub. The first time, pick the countries in Play Console (*Testing → Open testing*) |
| `promote` + `production` | moves that same bundle on (no new build) |
| `from` | which track `promote` takes its newest release from: `internal` (the default) or `beta`, for a build that went straight to open testing (an engine game uploaded with `--track beta`). The run's summary names the track, not a versionCode: `scripts/play_status.py` shows what each track holds |
| `upload` + `production` | straight to production, when no testing round is needed |
| `listing` | also publishes the store texts and graphics, with the release that needs them. The workflow publishes the texts first and then everything: Google rejects a language's graphics until its listing exists (a new app's second language). From the terminal, do the same by hand: `publishListing` with the `graphics/` folders set aside, then again with them |
| `draft` | the release is created as a draft: needed for an app's **first** release on a public track, open testing or production (Google answers "Only releases with status draft may be created on draft app" until the app has been published once; internal testing doesn't count). Then Play Console → *Publishing overview* → *Send changes for review*. Once approved, check the track's device segment: on the first open test it showed paused, and the testing link answered "App not available" until *Resume segment* was sent for review too |
| `dry_run` | builds and checks everything, publishes nothing |

Production waits for your approval in GitHub (*Review deployments* on the run).

**Play status** (Actions → Play status, also from the GitHub app): a table of every app's version
in this repo next to each Play track's releases and their status (`completed`, `draft`,
`inProgress`), marking the apps whose repo version is ahead of production. Read only
(`scripts/play_status.py`). "In review" isn't in Google's API: Play Console shows it.

**Android vitals**: `.venv/bin/python scripts/play_vitals.py` prints every app's user-perceived
crash, ANR, low-memory-kill, slow-start and slow-frame rates over 28 days, next to Google's
thresholds, and the two memory metrics Play acts on from 15 February 2027 (RSS + swap and bitmaps, 90th
percentile by app state and phone RAM, the highest of the last 7 days); `--devices` adds each app's phone models with the most slow frames, the place to
check a report that a game lags on some phone. Same
service account, through the Play Developer Reporting API (enabled in `lilloapps-play-publishing`
on 2026-11-07). Below Google's minimum of users an app gets no data ("—"): on 2026-11-07 every app did.

Once, in your own terminal (values go to GitHub through stdin, never through the chat):

```bash
scripts/set-release-secrets.sh <app>             # each app's upload key
scripts/set-release-secrets.sh --approval        # production waits for your approval (already set)
```

Each app's upload key lives in a GitHub environment named like the app folder. The service
account has **no key in GitHub**: the workflows (Release, Play status) exchange GitHub's OIDC token
for it through Workload Identity Federation, in `lilloapps-play-publishing` (pool `github`,
provider `lillo-android-apps`, accepting this repository's runs from `master` only; the service
account grants it `roles/iam.workloadIdentityUser`). A run from another branch can't publish.
The JSON key above stays on the Mac for the terminal. With Play App Signing, a leaked
upload key can be reset from Play Console: Google keeps the key that signs what users install.
Run the script again after changing a key.

### Each release from the terminal

Changes are committed as one edit and sent for review on their own; with **Managed publishing**
on (Publishing overview) you still press "Publish" after approval. Without credentials the same
steps work by hand in Play Console: upload the `.aab`, paste the notes (`<es-ES>…</es-ES><en-US>…</en-US>`),
then *Send changes for review*.

Expected review warnings that are fine to accept:
- *Devices no longer supported*: after raising `minSdk`.
- *Native code without debug symbols*: the `.so` files come from AndroidX, not our code.

## 7. After release

- [ ] Install from Play on a real phone and check the app starts.
- [ ] Watch Android vitals (crashes/ANRs) for a few days.
- [ ] Add anything new learned to `docs/lessons-learned.md` and a row in `apps/<app>/release-notes.md`.
