package com.jorgelillo.penultima

import android.app.Application
import android.content.ComponentName
import android.content.Intent
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.screenshottesting.tapTag
import kotlin.test.assertEquals
import kotlin.test.assertNotNull
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/** From the icon on a phone with no browser, through the real activities: the notice, and trying again. */
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7)
class NoticeFlowTest {
    @get:Rule
    val compose = createEmptyComposeRule()

    private val app = ApplicationProvider.getApplicationContext<Application>()

    @Before
    fun online() = app.connection(true)

    @Test
    fun `with no browser the notice shows, and trying again goes back to the launcher with the start page`() {
        val fromIcon = Intent(app, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        Robolectric.buildActivity(MainActivity::class.java, fromIcon).setup().destroy()
        val notice = assertNotNull(shadowOf(app).nextStartedActivity)

        ActivityScenario.launch<NoticeActivity>(notice).use {
            compose.onNodeWithTag("notice_no_browser").assertExists()
            compose.onNodeWithTag("get_chrome").assertDoesNotExist()
            compose.tapTag("try_again", TIMEOUT)

            val again = assertNotNull(shadowOf(app).nextStartedActivity)
            assertEquals(ComponentName(app, MainActivity::class.java), again.component)
            assertEquals(WebPage.START, again.dataString)
        }
    }

    @Test
    fun `without a connection the notice keeps the table to open`() {
        val table = "https://penultima.jorgelillo.workers.dev/m/aB3_dE6-hI9kL2nO5qR8tU"
        ActivityScenario.launch<NoticeActivity>(NoticeActivity.intent(app, Notice.Offline, table)).use {
            compose.onNodeWithTag("notice_offline").assertExists()
            compose.tapTag("try_again", TIMEOUT)
            assertEquals(table, assertNotNull(shadowOf(app).nextStartedActivity).dataString)
        }
    }

    private companion object {
        const val TIMEOUT = 5_000L
    }
}
