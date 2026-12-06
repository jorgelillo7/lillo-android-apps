package com.jorgelillo.stadiumevents

import android.os.Looper
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/**
 * Android 12 and older have no notifications permission, so the first open has nothing to ask: no
 * system dialog appears and the question counts as asked straight away.
 */
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, sdk = [32], application = NoEventsApplication::class)
class NotificationsQuestionOldAndroidTest {
    @get:Rule
    val compose = createEmptyComposeRule()

    private val app: NoEventsApplication = ApplicationProvider.getApplicationContext()

    private fun asked() = runBlocking(Dispatchers.IO) { app.repository.state.first().notificationsAsked }

    @Test
    fun androidTwelveAndOlderNeverShowTheNotificationsQuestion() {
        ActivityScenario.launch(MainActivity::class.java).use { scenario ->
            compose.waitUntil(TIMEOUT) {
                shadowOf(Looper.getMainLooper()).idle()
                asked()
            }
            scenario.onActivity { assertNull(shadowOf(it).lastRequestedPermission, "no permission dialog") }
            assertTrue(asked())
        }
    }

    private companion object {
        const val TIMEOUT = 10_000L
    }
}
