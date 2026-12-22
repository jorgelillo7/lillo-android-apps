package com.jorgelillo.christmascountdown.data

import android.app.Application
import android.content.Context
import androidx.datastore.preferences.core.PreferenceDataStoreFactory
import androidx.datastore.preferences.core.booleanPreferencesKey
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.stringSetPreferencesKey
import androidx.datastore.preferences.preferencesDataStoreFile
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import java.io.File
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/**
 * The released settings format: the file name and the raw keys written by earlier versions read back
 * through [SettingsRepository]. Renaming any of them in December would close every door a child opened.
 */
@RunWith(AndroidJUnit4::class)
@Config(application = Application::class)
class StoredStateTest {
    private val context: Context = ApplicationProvider.getApplicationContext()

    /** The app's own way in opens the same file, and a damaged one is kept beside it, not lost. */
    @Test
    fun aDamagedSettingsFileIsSetAsideAndTheAppStillStarts() = runBlocking {
        val file = context.preferencesDataStoreFile("settings")
        file.parentFile!!.mkdirs()
        file.writeBytes(ByteArray(64))
        val settings = SettingsRepository(context)
        assertEquals(emptySet(), settings.openedDoors(2026).first())
        settings.markDoorOpened(2026, 22)
        assertEquals(setOf(22), settings.openedDoors(2026).first())
        assertEquals(64, File(file.parentFile, "${file.name}.unreadable.1").length())
    }

    @Test
    fun settingsAndOpenedDoorsWrittenByReleasedVersionsStillRead() = runBlocking {
        assertEquals("settings", SETTINGS_FILE)
        val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
        try {
            val store = PreferenceDataStoreFactory.create(scope = scope) {
                context.preferencesDataStoreFile(SETTINGS_FILE)
            }
            store.edit {
                it[booleanPreferencesKey("sleeps_mode")] = true
                it[booleanPreferencesKey("music_enabled")] = true
                it[booleanPreferencesKey("reminder_prompt_dismissed")] = true
                it[stringSetPreferencesKey("advent_opened_2026")] = setOf("1", "3", "5")
                it[stringSetPreferencesKey("advent_opened_2025")] = setOf("24")
            }
            val settings = SettingsRepository(store)
            assertTrue(settings.sleepsMode.first())
            assertTrue(settings.musicEnabled.first())
            assertTrue(settings.reminderPromptDismissed.first())
            assertEquals(setOf(1, 3, 5), settings.openedDoors(2026).first())
            assertEquals(setOf(24), settings.openedDoors(2025).first())
            assertEquals(emptySet(), settings.openedDoors(2027).first())
            assertEquals(emptySet(), settings.donePlans(2026).first(), "no plan marked before the version that asks")
            store.edit { it[stringSetPreferencesKey("advent_done_2026")] = setOf("3", "5") }
            assertEquals(setOf(3, 5), settings.donePlans(2026).first())
            assertEquals(setOf(1, 3, 5), settings.openedDoors(2026).first())
        } finally {
            scope.cancel()
        }
    }
}
