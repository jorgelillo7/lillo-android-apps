package com.jorgelillo.decisionwheel.ui

import android.app.Application
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.test.assertTextContains
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.unit.dp
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.screenshottesting.FoldableQualifiers
import com.jorgelillo.core.screenshottesting.captureLightDark
import com.jorgelillo.decisionwheel.domain.AppState
import com.jorgelillo.decisionwheel.domain.Decision
import com.jorgelillo.decisionwheel.domain.Wheel
import com.jorgelillo.decisionwheel.ui.edit.EditScreen
import com.jorgelillo.decisionwheel.ui.home.HomeScreen
import com.jorgelillo.decisionwheel.ui.theme.WheelDark
import com.jorgelillo.decisionwheel.ui.theme.WheelLight
import com.jorgelillo.decisionwheel.ui.wheel.ResultCard
import com.jorgelillo.decisionwheel.ui.wheel.WheelScreen
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

@RunWith(AndroidJUnit4::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
// A bare Application: screens are drawn on their own, without the app's singletons.
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class WheelScreensScreenshotTest {
    @get:Rule
    val compose = createComposeRule()

    private val food =
        Wheel(
            "food",
            "Where should we eat?",
            listOf("Pizza", "Sushi", "Tacos", "Burger", "Thai", "Indian"),
            favorite = true
        )
    private val state = AppState(
        wheels = listOf(food, Wheel("plan", "Friday plan", listOf("Cinema", "Board games", "Bowling"))),
        history = listOf(
            Decision("food", "Pizza", 1_759_000_000_000),
            Decision("plan", "Bowling", 1_759_500_000_000),
            Decision("food", "Pizza", 1_759_800_000_000),
            Decision("food", "Sushi", 1_760_000_000_000)
        )
    )

    private fun shot(name: String, dark: Boolean, content: @Composable () -> Unit) =
        compose.captureLightDark(name, dark, { isDark, screen ->
            LilloTheme(if (isDark) WheelDark else WheelLight, screen)
        }, content = content)

    private fun home(name: String, dark: Boolean = true) =
        shot(name, dark) { HomeScreen(state, {}, {}, {}, {}, {}, {}, {}) }

    /** No decision yet: the card under the wheels offers a first spin on the favourite. */
    private fun firstSpin(name: String, dark: Boolean = true) =
        shot(name, dark) { HomeScreen(state.copy(history = emptyList()), {}, {}, {}, {}, {}, {}, {}) }

    private fun wheel(name: String, dark: Boolean = true) =
        shot(name, dark) { WheelScreen(food, state, {}, {}, {}, {}, {}, {}, {}) }

    @Test fun homePortrait() = home("home")

    @Test fun homePortraitLight() = home("home", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun homeLandscape() = home("home_landscape")

    @Test
    @Config(qualifiers = "+land")
    fun homeLandscapeLight() = home("home_landscape", dark = false)

    @Test
    fun homeFirstSpin() = firstSpin("home_first_spin")

    @Test
    fun homeFirstSpinLight() = firstSpin("home_first_spin", dark = false)

    // With the largest text the card needs more room: it shows only where it still fits.
    @Test
    @Config(fontScale = 2f)
    fun homeLargestFont() = home("home_large_font", dark = false)

    /** Wheels down to the bottom of the screen leave no room: the last result is a line under the title. */
    @Test
    fun theLastResultNeedsRoom() {
        val many = (1..8).map { Wheel("w$it", "Wheel $it", listOf("A", "B")) }
        compose.setContent {
            LilloTheme(WheelLight) { HomeScreen(state.copy(wheels = many + state.wheels), {}, {}, {}, {}, {}, {}, {}) }
        }
        compose.onNodeWithTag("last_result").assertDoesNotExist()
        compose.onNodeWithTag("hero_last").assertExists()
    }

    /** With room for the card, the last result is said once: no line under the title. */
    @Test
    fun theLastResultIsSaidOnce() {
        compose.setContent { LilloTheme(WheelLight) { HomeScreen(state, {}, {}, {}, {}, {}, {}, {}) } }
        compose.onNodeWithTag("last_result").assertExists()
        compose.onNodeWithTag("hero_last").assertDoesNotExist()
    }

    /** A phone turned sideways shows the last result as a line under the title, not as the card. */
    @Test
    @Config(qualifiers = "+land")
    fun theLastResultNeverShowsOnShortScreens() {
        compose.setContent { LilloTheme(WheelLight) { HomeScreen(state, {}, {}, {}, {}, {}, {}, {}) } }
        compose.onNodeWithTag("last_result").assertDoesNotExist()
        compose.onNodeWithTag("hero_last").assertExists()
    }

    /** An option accepted more than once is named under the title, with its count. */
    @Test
    fun theMostPickedOptionIsALineUnderTheTitle() {
        compose.setContent { LilloTheme(WheelLight) { HomeScreen(state, {}, {}, {}, {}, {}, {}, {}) } }
        compose.onNodeWithTag("hero_top").assertTextContains("Pizza (2)", substring = true)
    }

    /** The result card on its own: every wheel capture above is taken before a spin. */
    private fun result(name: String, dark: Boolean = true) = shot(name, dark) {
        Surface(Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.background) {
            Box(Modifier.padding(20.dp)) { ResultCard(winner = "Pizza", onAccept = {}, onAgain = {}, onRemove = {}) }
        }
    }

    @Test fun resultCard() = result("result_card")

    @Test fun resultCardLight() = result("result_card", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun resultCardLandscape() = result("result_card_landscape")

    // The longer Spanish labels at the largest text: both buttons still read whole.
    @Test
    @Config(qualifiers = "+es", fontScale = 2f)
    fun resultCardSpanishLargestFont() = result("result_card_es_large_font", dark = false)

    /** Sushi with three chances and Tacos with two: wider slices, on the wheel and in the editor's row. */
    private val weighted = food.copy(chances = mapOf("Sushi" to 3, "Tacos" to 2))

    @Test
    fun wheelWithChances() = shot("wheel_chances", dark = true) {
        WheelScreen(weighted, AppState(listOf(weighted)), {}, {}, {}, {}, {}, {}, {})
    }

    private fun editor(name: String, dark: Boolean = true) = shot(name, dark) {
        EditScreen(weighted, isNew = false, onSave = {}, onDelete = {}, onBack = {})
    }

    @Test fun editorPortrait() = editor("editor")

    @Test fun editorPortraitLight() = editor("editor", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun editorLandscape() = editor("editor_landscape")

    @Test
    @Config(fontScale = 2f)
    fun editorLargestFont() = editor("editor_large_font", dark = false)

    @Test fun wheelPortrait() = wheel("wheel")

    @Test fun wheelPortraitLight() = wheel("wheel", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun wheelLandscape() = wheel("wheel_landscape")

    @Test
    @Config(qualifiers = "+land")
    fun wheelLandscapeLight() = wheel("wheel_landscape", dark = false)

    // The wheel is the screen people come for: it must still fit with the largest text.
    @Test
    @Config(fontScale = 2f)
    fun wheelLargestFont() = wheel("wheel_large_font", dark = false)

    @Test
    @Config(qualifiers = "+land", fontScale = 2f)
    fun wheelLandscapeLargestFont() = wheel("wheel_landscape_large_font", dark = false)

    @Test
    @Config(qualifiers = FoldableQualifiers.INNER_SQUARE)
    fun wheelOnASquareInnerScreen() = wheel("wheel_fold_square")

    @Test
    @Config(qualifiers = FoldableQualifiers.OUTER_SIDEWAYS)
    fun wheelOnAFoldsOuterScreenSideways() = wheel("wheel_fold_outer_land")
}
