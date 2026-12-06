package com.jorgelillo.stadiumevents

import android.Manifest
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/**
 * Android 13 and newer ask for the notifications permission at the first open, and the question
 * counts as asked only once it was answered.
 */
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, sdk = [33], application = NoEventsApplication::class)
class NotificationsQuestionNewAndroidTest {
    @get:Rule
    val compose = createEmptyComposeRule()

    private val app: NoEventsApplication = ApplicationProvider.getApplicationContext()

    @Test
    fun androidThirteenAndNewerAskForTheNotificationsPermissionOnTheFirstOpen() {
        ActivityScenario.launch(MainActivity::class.java).use { scenario ->
            var requested: Array<String>? = null
            compose.waitUntil(TIMEOUT) {
                scenario.onActivity { requested = shadowOf(it).lastRequestedPermission?.requestedPermissions }
                requested != null
            }
            assertEquals(listOf(Manifest.permission.POST_NOTIFICATIONS), requested?.toList())
            assertFalse(runBlocking { app.repository.state.first().notificationsAsked }, "asked only once answered")
        }
    }

    private companion object {
        const val TIMEOUT = 10_000L
    }
}
