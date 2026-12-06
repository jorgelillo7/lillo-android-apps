package com.jorgelillo.christmascountdown.ui

import android.app.Application
import android.provider.Settings
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.size
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.unit.dp
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.jorgelillo.christmascountdown.ui.components.Snowfall
import com.jorgelillo.christmascountdown.ui.theme.ChristmasLight
import com.jorgelillo.core.designsystem.LilloTheme
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

@RunWith(AndroidJUnit4::class)
@Config(application = Application::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
class SnowfallTest {
    @get:Rule
    val compose = createComposeRule()

    /** Whether two seconds of snow change what is drawn, with the phone's animator scale at [scale]. */
    private fun snowMoves(scale: Float): Boolean {
        Settings.Global.putFloat(
            ApplicationProvider.getApplicationContext<Application>().contentResolver,
            Settings.Global.ANIMATOR_DURATION_SCALE,
            scale
        )
        compose.mainClock.autoAdvance = false
        compose.setContent {
            LilloTheme(ChristmasLight) {
                Box(Modifier.size(200.dp).background(Color.Gray)) { Snowfall(Modifier.fillMaxSize()) }
            }
        }
        compose.mainClock.advanceTimeByFrame()
        val before = compose.onRoot().captureToImage().toPixelMap()
        compose.mainClock.advanceTimeBy(2_000)
        val after = compose.onRoot().captureToImage().toPixelMap()
        return (0 until before.width).any { x -> (0 until before.height).any { y -> before[x, y] != after[x, y] } }
    }

    @Test
    fun snowFalls() {
        assertTrue(snowMoves(scale = 1f))
    }

    @Test
    fun snowStaysStillWithRemoveAnimationsOn() {
        assertFalse(snowMoves(scale = 0f))
    }
}
