package com.jorgelillo.christmascountdown

import android.content.Intent
import android.graphics.BitmapFactory
import android.net.Uri
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.core.content.IntentCompat
import androidx.test.core.app.ActivityScenario
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.screenshottesting.advanceUntilShown
import java.io.File
import kotlin.test.assertEquals
import kotlin.test.assertNotNull
import kotlin.test.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/** Share, from the button to the file another app gets. */
@RunWith(AndroidJUnit4::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(
    qualifiers = RobolectricDeviceQualifiers.Pixel7,
    application = TestChristmasCountdownApplication::class
)
class SharePictureTest {
    @get:Rule
    val compose = createEmptyComposeRule()

    @Test
    fun shareSendsThePictureWithTheMessage() {
        ActivityScenario.launch(MainActivity::class.java).use { scenario ->
            compose.mainClock.autoAdvance = false
            compose.advanceUntilShown("share", 10_000, 500)
            compose.onNodeWithTag("share").performClick()
            var chooser: Intent? = null
            compose.waitUntil(20_000) {
                compose.mainClock.advanceTimeBy(500)
                scenario.onActivity { chooser = shadowOf(it).nextStartedActivity }
                chooser != null
            }
            val send =
                assertNotNull(IntentCompat.getParcelableExtra(chooser!!, Intent.EXTRA_INTENT, Intent::class.java))
            assertEquals("image/png", send.type)
            assertTrue(send.getStringExtra(Intent.EXTRA_TEXT)!!.startsWith("Christmas in 23 days and 14 hours! 🎄"))
            assertNotNull(IntentCompat.getParcelableExtra(send, Intent.EXTRA_STREAM, Uri::class.java))
            scenario.onActivity {
                val picture = BitmapFactory.decodeFile(File(it.cacheDir, "shared/christmas.png").path)
                assertEquals(1080 to 1080, picture.width to picture.height)
            }
        }
    }
}
