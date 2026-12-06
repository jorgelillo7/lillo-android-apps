package com.jorgelillo.decisionwheel

import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performImeAction
import androidx.compose.ui.test.performTextInput
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.platform.JsonStoreRule
import com.jorgelillo.core.screenshottesting.tapTag
import com.jorgelillo.decisionwheel.domain.AppState
import java.io.File
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/**
 * The app's main journeys through the real MainActivity on the JVM, like tools/smoke_test.sh on an
 * emulator but in seconds: spin a preset wheel and accept the result; create a wheel. Each test
 * starts from the preset wheels ([JsonStoreRule]).
 */
@OptIn(ExperimentalTestApi::class)
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7)
class WheelFlowTest {
    @get:Rule(order = 0)
    val stores = JsonStoreRule()

    @get:Rule(order = 1)
    val compose = createAndroidComposeRule<MainActivity>()

    private fun tap(tag: String) = compose.tapTag(tag, TIMEOUT)

    private fun saved(): AppState =
        runBlocking { (compose.activity.application as DecisionWheelApplication).repository.state.first() }

    @Test
    fun spinAPresetWheelAndAcceptTheResult() {
        compose.waitUntilExactlyOneExists(hasTestTag("wheel_preset-eat-out"), TIMEOUT)
        tap("wheel_preset-eat-out")

        // The tick is ready before the first spin: written to the cache when the wheel opens.
        val tick = File(compose.activity.cacheDir, "tick.wav")
        compose.waitUntil(TIMEOUT) { tick.exists() }

        // The spin takes a few seconds of animation; the result card offers to accept it. A spin
        // turned down with "Spin again" is not history: only an accepted result is.
        tap("spin")
        tap("again")
        compose.waitUntilExactlyOneExists(hasTestTag("accept"), TIMEOUT)
        assertTrue(saved().history.isEmpty())
        tap("accept")
        compose.waitUntil(TIMEOUT) { saved().history.isNotEmpty() }
        val decision = saved().history.single()
        assertEquals("preset-eat-out", decision.wheelId)
        assert(decision.option in saved().wheel("preset-eat-out")!!.options)

        // Home shows the result under the wheels; "Spin again" opens its wheel.
        tap("back")
        compose.waitUntilExactlyOneExists(hasText(decision.option), TIMEOUT)
        tap("spin_again")
        compose.waitUntilExactlyOneExists(hasTestTag("spin"), TIMEOUT)
    }

    @Test
    fun createAWheel() {
        compose.waitUntilExactlyOneExists(hasTestTag("new_wheel"), TIMEOUT)
        tap("new_wheel")
        compose.onNodeWithTag("name").performTextInput("Smoke")
        listOf("One", "Two", "Three").forEach { option ->
            compose.onNodeWithTag("new_option").performTextInput(option)
            compose.onNodeWithTag("new_option").performImeAction()
        }
        tap("save")
        // Saving a new wheel opens it, ready to spin.
        compose.waitUntilExactlyOneExists(hasTestTag("spin"), TIMEOUT)
        val created = saved().wheels.single { it.name == "Smoke" }
        assertEquals(listOf("One", "Two", "Three"), created.options)
    }

    private companion object {
        const val TIMEOUT = 10_000L
    }
}
