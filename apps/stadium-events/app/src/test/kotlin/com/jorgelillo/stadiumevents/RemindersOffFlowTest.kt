package com.jorgelillo.stadiumevents

import android.Manifest
import android.provider.Settings
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollTo
import androidx.lifecycle.Lifecycle
import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.work.testing.WorkManagerTestInitHelper
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.stadiumevents.data.FeedFetcher
import kotlin.test.assertEquals
import kotlinx.coroutines.runBlocking
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/** The app with no events at all: tomorrow is always quiet. */
class NoEventsApplication : StadiumEventsApplication() {
    override val fetcher = FeedFetcher { """{"version": 1, "events": []}""" }

    override fun onCreate() {
        WorkManagerTestInitHelper.initializeTestWorkManager(this)
        super.onCreate()
    }
}

/**
 * The notifications question was answered "Don't allow": the calm day says the reminders are off,
 * opens the app's notification settings, and drops the notice once they are on and the user is back.
 * One test per class: the app's DataStore file can only be open once per process.
 */
@OptIn(ExperimentalTestApi::class)
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = NoEventsApplication::class)
class RemindersOffFlowTest {
    @get:Rule
    val compose = createEmptyComposeRule()

    private val app: NoEventsApplication = ApplicationProvider.getApplicationContext()

    @Test
    fun refusedRemindersSayTheyAreOffAndLeadToTheSettings() {
        runBlocking { app.repository.markNotificationsAsked() }
        ActivityScenario.launch(MainActivity::class.java).use { scenario ->
            compose.waitUntilAtLeastOneExists(hasTestTag("reminders_on"), TIMEOUT)
            compose.onNodeWithTag("reminders_on").performScrollTo().performClick()
            val settings = shadowOf(app).nextStartedActivity
            assertEquals(Settings.ACTION_APP_NOTIFICATION_SETTINGS, settings.action)
            assertEquals(app.packageName, settings.getStringExtra(Settings.EXTRA_APP_PACKAGE))

            shadowOf(app).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
            scenario.moveToState(Lifecycle.State.STARTED)
            scenario.moveToState(Lifecycle.State.RESUMED)
            compose.waitUntilDoesNotExist(hasTestTag("reminders_on"), TIMEOUT)
        }
    }

    private companion object {
        const val TIMEOUT = 10_000L
    }
}
