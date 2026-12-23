pluginManagement {
    includeBuild("build-logic")
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

// Lifts transitive libraries with a published advisory to their patched release (build-logic).
plugins {
    id("jorgelillo.security-floors")
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}

enableFeaturePreview("TYPESAFE_PROJECT_ACCESSORS")

rootProject.name = "lillo-android-apps"

// Shared modules
include(":core:designsystem")
include(":core:platform")
include(":core:sharelink")
include(":core:screenshot-testing")
include(":core:testing")
include(":core:baselineprofile")
include(":core:reminders")

// Christmas Countdown
include(":apps:christmas-countdown:app")
include(":apps:christmas-countdown:domain")
include(":apps:christmas-countdown:baselineprofile")

// Decision wheel ("What next?")
include(":apps:decision-wheel:app")
include(":apps:decision-wheel:domain")
include(":apps:decision-wheel:baselineprofile")

// Who's lying? (impostor party game)
include(":apps:whos-lying:app")
include(":apps:whos-lying:domain")
include(":apps:whos-lying:baselineprofile")

// ¿Solo quedará uno? (tournaments)
include(":apps:tournaments:app")
include(":apps:tournaments:domain")
include(":apps:tournaments:baselineprofile")

// ¿Te pilla la chancla? (slipper runner)
include(":apps:slipper:app")
include(":apps:slipper:domain")
include(":apps:slipper:baselineprofile")

// ¿Hay jaleo? Metropolitano (stadium events for the neighbours)
include(":apps:stadium-events:app")
include(":apps:stadium-events:domain")
include(":apps:stadium-events:baselineprofile")

// La penúltima (a Trusted Web Activity over its web page: one module, no rules of its own)
include(":apps:penultima:app")

// Sumandos: suma y dispara (Godot game in engine/; this module only publishes it)
include(":engine:summandos:play")

// ¿Quién llora esta jornada? / El Gran Llorón (Godot penalty shootout; this module only publishes it)
include(":engine:league-cards:play")

// ¿Hoyo en uno? / Putt Dash (Godot minigolf race; this module only publishes it)
include(":engine:minigolf:play")

// Lillomon (Godot monster-taming RPG, a beta sent as an APK; this module only holds its Play side)
include(":engine:lillomon:play")
