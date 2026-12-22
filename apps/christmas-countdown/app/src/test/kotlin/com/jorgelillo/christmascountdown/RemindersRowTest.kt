package com.jorgelillo.christmascountdown

import android.Manifest
import android.content.Intent
import android.provider.Settings
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollTo
import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.screenshottesting.advanceUntilShown
import kotlin.test.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/** About's reminders row, after "No, thanks" on the first run's card or a permission given and forgotten. */
@RunWith(AndroidJUnit4::class)
@Config(
    qualifiers = RobolectricDeviceQualifiers.Pixel7,
    application = TestChristmasCountdownApplication::class
)
class RemindersRowTest {
    @get:Rule
    val compose = createEmptyComposeRule()

    private val app = ApplicationProvider.getApplicationContext<TestChristmasCountdownApplication>()

    /** What tapping the row started: an activity, or the permission's question. */
    private fun tapTheRow(): Intent? {
        var started: Intent? = null
        ActivityScenario.launch(MainActivity::class.java).use { scenario ->
            compose.mainClock.autoAdvance = false
            compose.advanceUntilShown("about", 10_000, 500)
            compose.onNodeWithTag("about").performClick()
            compose.advanceUntilShown("reminders_row", 10_000, 500)
            compose.onNodeWithTag("reminders_row").performScrollTo().performClick()
            compose.mainClock.advanceTimeBy(1_000)
            scenario.onActivity { started = shadowOf(it).nextStartedActivity }
        }
        return started
    }

    @Test
    fun withRemindersOnTheRowOpensTheirSettings() {
        shadowOf(app).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        val settings = tapTheRow()
        assertEquals(Settings.ACTION_APP_NOTIFICATION_SETTINGS, settings?.action)
        assertEquals(app.packageName, settings?.getStringExtra(Settings.EXTRA_APP_PACKAGE))
    }

    @Test
    fun withoutThePermissionTheRowAsksForIt() {
        shadowOf(app).denyPermissions(Manifest.permission.POST_NOTIFICATIONS)
        val asked = tapTheRow()
        assertEquals("android.content.pm.action.REQUEST_PERMISSIONS", asked?.action)
    }
}
