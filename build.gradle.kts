// Plugins are declared here (not applied) so every module resolves them from one classloader.
plugins {
    alias(libs.plugins.android.application) apply false
    alias(libs.plugins.android.library) apply false
    alias(libs.plugins.android.test) apply false
    alias(libs.plugins.baselineprofile) apply false
    alias(libs.plugins.kotlin.jvm) apply false
    alias(libs.plugins.compose.compiler) apply false
    alias(libs.plugins.kotlin.serialization) apply false
    alias(libs.plugins.play.publisher) apply false
    alias(libs.plugins.roborazzi) apply false
    alias(libs.plugins.spotless)
}

// One formatter for the whole repo (rules in .editorconfig): ./gradlew spotlessApply fixes, spotlessCheck verifies.
spotless {
    kotlin {
        target("**/*.kt")
        targetExclude("**/build/**", ".claude/**")
        // Plus the community's Compose rules (modifier order, naming, state hoisting…).
        val composeRules = libs.composeRules.ktlint.get()
        ktlint()
            .customRuleSets(listOf("${composeRules.module}:${composeRules.version}"))
            // The theme's own CompositionLocals: the app's palette and the user's light/dark choice (LilloTheme.kt).
            .editorConfigOverride(
                mapOf(
                    "compose_allowed_composition_locals" to "LocalLilloPalette,LocalLilloThemeMode",
                    // Off by default in ktlint 1.x and marked for removal in 2.0: an unused import fails spotlessCheck.
                    "ktlint_standard_no-unused-imports" to "enabled"
                )
            )
    }
    kotlinGradle {
        target("**/*.gradle.kts")
        targetExclude("**/build/**", ".claude/**")
        ktlint()
    }
}
