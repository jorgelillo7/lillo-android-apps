package com.jorgelillo.tournaments.ui

import android.app.Application
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.hapticfeedback.HapticFeedback
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.test.junit4.StateRestorationTester
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.tournaments.domain.Format
import com.jorgelillo.tournaments.domain.Stage
import com.jorgelillo.tournaments.domain.Tournaments
import com.jorgelillo.tournaments.ui.theme.ArenaDark
import com.jorgelillo.tournaments.ui.tournament.TournamentScreen
import kotlin.random.Random
import kotlin.test.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** The champion decided while watching is celebrated (confetti and a buzz) once. */
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class CelebrationTest {
    @get:Rule
    val compose = createComposeRule()

    /** The screen recreated afterwards (a rotation) does not celebrate the same champion again. */
    @Test
    fun theChampionIsCelebratedOnceNotAgainWhenTheScreenIsRecreated() {
        var cup = Tournaments.create("t", "Cup", 0, listOf("Ann", "Bob"), Format.ELIMINATION, random = Random(1))
        var buzzes = 0
        val haptics = object : HapticFeedback {
            override fun performHapticFeedback(hapticFeedbackType: HapticFeedbackType) {
                buzzes++
            }
        }
        var shown by mutableStateOf(cup)
        val restoration = StateRestorationTester(compose)
        restoration.setContent {
            CompositionLocalProvider(LocalHapticFeedback provides haptics) {
                LilloTheme(ArenaDark) { TournamentScreen(shown, onChange = {}, onDelete = {}, onBack = {}) }
            }
        }
        compose.waitForIdle()
        assertEquals(0, buzzes)

        cup = Tournaments.record(cup, cup.round(Stage.ELIMINATION, 1).single(), 2, 0)
        compose.runOnIdle { shown = cup }
        compose.waitForIdle()
        assertEquals(1, buzzes)

        restoration.emulateSavedInstanceStateRestore()
        compose.waitForIdle()
        assertEquals(1, buzzes)

        // The final's result cleared, then the same winner entered again: celebrated again.
        val final = cup.round(Stage.ELIMINATION, 1).single()
        cup = Tournaments.clear(cup, final)
        compose.runOnIdle { shown = cup }
        compose.waitForIdle()
        cup = Tournaments.record(cup, cup.round(Stage.ELIMINATION, 1).single(), 2, 0)
        compose.runOnIdle { shown = cup }
        compose.waitForIdle()
        assertEquals(2, buzzes)
    }
}
