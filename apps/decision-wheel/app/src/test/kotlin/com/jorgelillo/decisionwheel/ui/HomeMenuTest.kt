package com.jorgelillo.decisionwheel.ui

import android.app.Application
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.decisionwheel.domain.AppState
import com.jorgelillo.decisionwheel.domain.Wheel
import com.jorgelillo.decisionwheel.ui.home.HomeScreen
import com.jorgelillo.decisionwheel.ui.theme.WheelLight
import kotlin.test.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** The home's overflow menu: its two settings flip whatever they currently are. */
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class HomeMenuTest {
    @get:Rule
    val compose = createComposeRule()

    private val sound = mutableListOf<Boolean>()
    private val avoidRepeats = mutableListOf<Boolean>()

    private fun openMenu(state: AppState) {
        compose.setContent {
            LilloTheme(WheelLight) {
                HomeScreen(
                    state = state,
                    onOpen = {},
                    onNew = {},
                    onAvoidRepeats = { avoidRepeats += it },
                    onSound = { sound += it },
                    onAbout = {},
                    onToggleFavorite = {},
                    onRestorePresets = {}
                )
            }
        }
        compose.onNodeWithTag("more").performClick()
    }

    private val wheels = AppState(wheels = listOf(Wheel("food", "Food", listOf("Pizza", "Sushi"))))

    /** A setting that is on is turned off by its menu entry, and one that is off is turned on. */
    @Test
    fun theSoundEntryTurnsASoundThatIsOnOff() {
        openMenu(wheels.copy(soundOn = true))
        compose.onNodeWithText("Sound").performClick()
        assertEquals(listOf(false), sound)
        assertEquals(emptyList(), avoidRepeats)
    }

    @Test
    fun theSoundEntryTurnsASoundThatIsOffOn() {
        openMenu(wheels.copy(soundOn = false))
        compose.onNodeWithText("Sound").performClick()
        assertEquals(listOf(true), sound)
    }

    @Test
    fun theAvoidRepeatsEntryTurnsTheSettingOffWhenItIsOn() {
        openMenu(wheels.copy(avoidRepeats = true))
        compose.onNodeWithText("Avoid repeats").performClick()
        assertEquals(listOf(false), avoidRepeats)
        assertEquals(emptyList(), sound)
    }

    @Test
    fun theAvoidRepeatsEntryTurnsTheSettingOnWhenItIsOff() {
        openMenu(wheels.copy(avoidRepeats = false))
        compose.onNodeWithText("Avoid repeats").performClick()
        assertEquals(listOf(true), avoidRepeats)
    }
}
