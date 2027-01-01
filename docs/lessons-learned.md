# Lessons learned

Short, one line each. Add to it whenever something bites.

- **Test the release build before uploading.** v4's toolchain upgrade crashed on start only in
  release (R8). `tools/smoke_test.sh` exists for this.
- **Verify the bundle you upload** with `scripts/verify-bundle.sh`: version, signature, permissions.
  A stale `.aab` from an earlier build is easy to grab by mistake.
- **Inactive developer accounts get closed.** Log in and ship something at least once a year.
- **Keep the keystore and its password backed up outside the repo.** Without them you need an
  upload key reset (days).
- **Files with a leading space** (` keystore.properties`) dodge `.gitignore`. Check `git status`
  before committing anything near secrets.
- **Don't host the privacy policy in a repo you may rename**: GitHub Pages URLs don't redirect.
- **Stacked PRs**: merging the base PR with `--delete-branch` closes the child PR. Retarget the
  child to `master` first.
- **Don't publish a store listing ahead of the release** that adds the features it describes.
- **The emulator is heavy on this Mac.** Run capture/test scripts in the foreground with Chrome
  closed; background jobs get killed under memory pressure.
- **`.properties` files are read as ISO-8859-1.** A UTF-8 "ó" in a path broke
  `keystore.properties`. Keys now live in `~/Projects/documentation/keys/<app>/` (ASCII, no spaces),
  and `scripts/new-upload-key.sh` still escapes non-ASCII as `\uXXXX` just in case.
- **Compose dialogs are separate windows**: `testTagsAsResourceId` set on the activity content does
  not reach them; set it on the dialog modifier too, or UI scripts cannot find their buttons.
- **Keep `@Serializable` classes in a module with the serialization plugin.** Missing it compiles
  fine and crashes at runtime ("Serializer for class … is not found").

- **Screenshots in the middle of a drag:** `adb shell input swipe` releases at the end, so a
  "hold to reveal" screen is already closed when you capture it. Drive the finger by hand:
  `adb shell input motionevent DOWN x y`, a few `MOVE x y`, `screencap`, then `UP x y`.

- **Test short landscape screens too.** Handhelds like the AYN Thor run phone apps on a wide, low
  screen: a layout that only fits portrait cut the reveal text, shrank the drawing canvas to a
  stamp and hid the players on the vote screen. Rotate the emulator
  (`adb shell settings put system user_rotation 1`) and check every screen; `isShortScreen()`
  (height < 480 dp) switches to compact layouts. A UI battery can play every scenario sideways
  (whos-lying `battery_test.py --landscape`); make it check each screenshot really is landscape:
  something resets the rotation when a run starts, and a whole "landscape" scenario once ran upright.
- **A bottom bar eats short screens.** A big button plus a text button below the content left about
  130 dp for the result, ranking and podium in landscape. `LilloPage(sideActionsWhenShort = true)`
  moves the actions beside the content; opt-in per screen, not for screens whose bottom changes
  mid-gesture (the reveal curtain).
- **Compose only redraws what it can observe.** A screen that reads a plain `var` of a mutable domain
  object never updates when it changes (the "next vote" button never came back after a wrong Drifter
  guess). Keep UI state in `StateFlow` / `mutableStateOf`, or immutable objects replaced on change.
- **Stacked PRs and `--delete-branch`.** Squash-merging the lower PR with `--delete-branch` deletes
  the upper PR's base, and GitHub closes the upper PR for good. Retarget the upper PR to `master`
  first (or rebase it onto `master` once the lower one is in), then delete the branch.
- **One UI run on the emulator at a time.** Two scripts driving the same emulator (a smoke test
  moved to the background by a timeout plus a new one in the foreground) tap over each other and
  crash `uiautomator` ("already registered"): every result of that round is void. Wait for the
  background run to report before starting another, even if `ps` doesn't show it.
- **Smoke tests uninstall first.** Once an app has an upload key, its release build is signed
  differently from the debug build on the emulator and `adb install -r` fails with
  `INSTALL_FAILED_UPDATE_INCOMPATIBLE`.
- **CI emulators: the ATD image, one job per app.** On GitHub's runners the `google_apis` image
  died on whos-lying right after its home screen in 9 of 11 runs (also with 4 GB of RAM, API 35
  and AOSP; no host OOM, nothing in logcat): a fresh boot indexes Google apps in the background.
  Google's Automated Test Device image (`google_atd`) passed every run. Six apps in a row on one
  emulator also took an hour, so each app runs in its own job. ATD shows no on-screen keyboard:
  close it with `hide_keyboard`, never a bare BACK, which leaves the screen.
- **Flow tests and DataStore.** Compose's test clock waits for recomposition and animations, not for
  DataStore writes on its IO thread. After a tap that saves, wait on the store (`waitUntil` on the
  saved state), not on the screen, or the next tap hits a button that is about to go. The same gap
  hid a real race twice: decision-wheel and tournaments opened a new item before its save landed.
- **An app's first production release is a draft.** Until an app has been published once (internal
  testing doesn't count), the Play API refuses any production release that isn't a draft ("Only
  releases with status draft may be created on draft app"). Run the Release workflow with
  `draft=true`, then send it for review in Play Console. Later releases go out from CI as usual.
- **Play Console's edge-to-edge "recommended actions" are expected.** Every app shows "edge-to-edge
  may not work for all users" and "deprecated APIs: Window.setStatusBarColor /
  setNavigationBarColor". The obfuscated places (e.g. `d30.b`) map to
  `androidx.activity.EdgeToEdgeApi23/26/29/35` (check `build/outputs/mapping/release/mapping.txt`):
  the library behind `enableEdgeToEdge()`, which we call in `installLilloWindow`, still paints the
  bars transparent that way on Android < 15. Nothing to change; the screens already handle insets.
  "Bitmap without downsampling" in decision-wheel is `ShortcutInfoCompat` (launcher shortcuts'
  icons), and the picture-in-picture suggestion only fits video apps.
- **Flow tests and DataStore, again (2026-10).** After the dependency update, whos-lying's and
  tournaments' flow tests failed now and then on CI only (2 in 4 full-suite runs), never alone or on
  the Mac: a button enabled from saved state (whos-lying's Continue after adding players) or a sheet
  still closing (tournaments' result) was tapped before the save landed. Fixed by waiting on the
  store, as above. To hunt this kind of flake: a temporary workflow on a scratch branch that runs
  the whole `./gradlew test --rerun` in parallel jobs (CI's cache hides reruns) and prints the
  failures; a failing `tap` should name the tag and print the screen (`GameFlowTest.tap`).
- **A plugin that adds build types adds publish tasks too.** The baseline profile plugin's
  `nonMinifiedRelease` and `benchmarkRelease` got Gradle Play Publisher tasks: `publishListing`
  uploaded the screenshots three times ("more than 8 screenshots") and `publishBundle` would have
  sent three bundles. Disabled per variant in the convention plugin; check `publishBundle --dry-run`.
- **Test the content users actually get.** The sample deck's longest card is 89 characters, the
  league's private one 140: a card that fit in every test vanished on a tester's phone with a large
  font. Size tests on the longest real text, on a small screen with font scale 1.3.
- **The app-signing SHA-256 comes from the API too**, once a bundle is uploaded: the Play API's
  `generatedApks/<versionCode>` lists each generated APK with `certificateSha256Hash` (Play's signing
  key, not the upload key). No Play Console visit needed for `assetlinks.json`.
- **A new app's listing in a second language can't be created together with its graphics**
  (stadium-events, 2026-11-11: "Listing for language 'en-US' not found"). The Release workflow now
  publishes the texts first, then the graphics; the release-android-app skill says the same.
- **Never replace a reminder job from `Application.onCreate`.** WorkManager starts a dead app's
  process to run a due job, and `onCreate` runs first: re-planning there with REPLACE cancelled
  the job it was started for, so reminders only arrived when the app happened to be alive.
  Start-up uses `LilloSchedule.ensure`; only the job itself replaces. Reproduce with the process
  killed (`am kill` after HOME, never `force-stop`, which drops the jobs) and wait for the slot.

- **SCons profiles are read as variables**: one `module_x_enabled = "no"` per line. A loop through
  `globals()` is ignored without a word, and the engine builds with the modules still in.
- **Godot's fallback text server can break a display font's kerning** ("CAPTAIN" drew as "AIN
  CAPT" with Luckiest Guy). Keep `text_server_adv` in slim engines; it costs ~1.7 MB.
- **Godot's Gradle template build needs JDK 17 to 23** (`--aab` runs it on Homebrew's openjdk@21);
  JDK 25/26 alone does not work. The APK path reuses the official template APK of the same version;
  the bundle path swaps the custom `libgodot_android.so` into the template's `.aar`.
- **`sdkmanager` is deprecated**, and `yes | sdkmanager` exits 141 under `pipefail` even when it
  worked: use `cmdline-tools/latest/bin/android sdk install <package>`.
- **A cold Android emulator can fail to create the Vulkan surface** on an app's first launch.
  Launch again before blaming the build.
- **Broken horizontal lines at even heights, on some phones only, are the GPU driver** (Adreno 7xx
  and 8xx under Vulkan, a Realme 14 Pro among them, [godot#115217](https://github.com/godotengine/godot/issues/115217)): blended
  drawing into a target the exact size of the screen. No emulator or Mac shows it. Multisampling
  avoids it: `anti_aliasing/quality/msaa_2d=1`, and `msaa_3d` where the main screen draws 3D.
- **The Mac window can't be taller than the screen**: Godot store screenshots (1080x2424) are drawn
  off-screen in a SubViewport (`LilloCapture.rehost`).
- **Godot only reimports a model when the model file changes**: after editing an import script's
  input (the kept-animations list), delete the model's `.godot/imported` files.
- **GDScript's `PackedStringArray` has no `any()`** (twice): join it, or convert to `Array`.
- **Stacked PRs and squash merges conflict**: once the base PR is squashed, merge master into the
  child keeping the already-reviewed tree (`read-tree`), instead of force-pushing a rewrite.
- **A tint multiplies a texture**: a green model tinted orange comes out olive. Repaint with the
  texture's luminance and the team hue (`LilloMaterials.team`).
- **Third-party sources may refuse automated downloads** (OpenGameArt answers 403): plan for the
  owner to download by hand, or make the asset.
- **Godot's `Input.vibrate_handheld` needs `permissions/vibrate=true`** in the Android export preset:
  without it the phone never buzzes and nothing is logged. Check the APK with `aapt2 dump permissions`.
- **A container resets its child's scale** (`fit_child_in_rect`): to shrink a card inside a
  `CenterContainer`, scale the container, after a frame so the card is laid out.
- **KayKit 1.1 characters ship without animations**: the clips live in the rig files
  (`Rig_Medium_*.glb`, `Rig_Large_*.glb`); `scripts/glb_add_animations.py` copies them in by bone name.
- **Paid assets never go in a public repo**, even CC0 ones: keep them in
  `~/Projects/documentation/assets/` and copy them in with a checksum.
