# Toolchain

## Versions (December 2026)

| Tool | Version | Where it is set |
|---|---|---|
| Android Studio | 2026.2.2 "Rabbit" (bundled JBR = JDK 25) | installed app |
| CI JDK | 25 | `java-version` in `.github/workflows/` |
| Gradle | 9.9.4 | `gradle/wrapper/gradle-wrapper.properties` |
| Android Gradle Plugin | 9.5.3 | `gradle/libs.versions.toml` |
| Kotlin | 2.4.21 | `gradle/libs.versions.toml` |
| compileSdk / targetSdk / minSdk | 37.2 / 37 / 24 | `gradle/libs.versions.toml` |
| Compose BOM | 2026.12.00 | `gradle/libs.versions.toml` |
| Baseline profile plugin / Macrobenchmark | 1.5.0 | `gradle/libs.versions.toml` |
| Java bytecode target | 17 | `build-logic/.../KotlinAndroid.kt` |
| Godot (engine games) | 4.7.2 | `scripts/godot.sh` |
| GUT (engine game tests) | 9.6.1 | `scripts/engine-test.sh` |

All dependency versions live in **one file**, `gradle/libs.versions.toml`. Shared Android/Kotlin
settings live in the convention plugins under `build-logic/`.

## Terminal setup

```bash
source scripts/env.sh   # JAVA_HOME = Android Studio's JDK, ADB, ANDROID_HOME
git config core.hooksPath .githooks   # once per clone: the pre-commit hook (no bought assets)
```

The shell's default `java` (Homebrew) is newer than Gradle supports; always use Android Studio's JDK.

## Upgrading

1. Check latest versions:
   - AGP: https://developer.android.com/build/releases/gradle-plugin
   - Gradle: https://gradle.org/releases/
   - Kotlin: https://kotlinlang.org/docs/releases.html
   - AndroidX: https://developer.android.com/jetpack/androidx/versions
2. Bump versions in `libs.versions.toml`. For Gradle, edit `distributionUrl` in
   `gradle/wrapper/gradle-wrapper.properties`, then run
   `./gradlew wrapper --gradle-version X --gradle-distribution-sha256-sum "$(curl -sL https://services.gradle.org/distributions/gradle-X-bin.zip.sha256)"`
   to refresh the scripts and keep the pinned checksum.
3. If `checkDebugAarMetadata` fails with *"requires compileSdk N / AGP X"*, a library needs a newer
   platform: bump `compileSdk` (and install it: `cmdline-tools/latest/bin/android sdk install "platforms;android-N.0"`, since `sdkmanager` is deprecated; a minor level
   such as `37.1` goes in the catalog as `"37.1"` and installs as `"platforms;android-37.1"`) or AGP.
4. Run `./gradlew test lint bundleRelease`, then the app's `tools/smoke_test.sh`
   (**release build**, not debug: R8 rules only bite there).

## Gotchas we hit

- **AGP 9 has Kotlin built in.** Don't apply `org.jetbrains.kotlin.android`. `CommonExtension` is no
  longer generic. The Compose compiler plugin is still needed.
- **R8 strict full mode (AGP 9 default)** stops keeping implicit constructors for `-keep class X`
  rules. Room's rule lost `WorkDatabase_Impl()` and the release crashed on start. The fix lives in
  `core/reminders/consumer-rules.pro`, applied to every app that depends on `:core:reminders`:
  ```
  -keep class * extends androidx.room.RoomDatabase { <init>(); }
  ```
- **AndroidX version chains:** Compose 1.12+, core 1.19+ and lifecycle 2.11+ require compileSdk 37
  and AGP 9.1+. You can't bump one without the others.
- **JDK 25 `keytool` crashes in Spanish locale** (`MissingFormatArgumentException`). Run it with
  `-J-Duser.language=en` (`scripts/verify-bundle.sh` does).
- **Old Gradle (8.x) can't run on JDK 25.** To rebuild an old tag, download a JDK 21 (Adoptium)
  and point `JAVA_HOME` to it just for that build.
- **The Mac has 8 GB RAM.** Emulator + Android Studio + Gradle don't fit together: close Chrome,
  and stop the emulator (`scripts/emulator.sh stop`) during long builds.
- **An API 37 AVD that hangs on boot, then segfaults.** The log shows `hvf is not enabled on this
  aarch64 host` and `qemu_mprotect__osdep: mprotect failed: Permission denied`. Command-line Tools
  19.0 and older can't read an API level with a minor version, so `avdmanager` writes
  `target=android-0` and the emulator runs without the hypervisor. Fix the line in
  `~/.android/avd/<avd>.ini` (`target=android-37.0`) and keep the tools current:
  `cmdline-tools/latest/bin/android sdk update` (20.0 or newer).
