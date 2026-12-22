package com.jorgelillo.christmascountdown.data

import android.content.Context
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.booleanPreferencesKey
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.stringSetPreferencesKey
import com.jorgelillo.core.platform.openPreferences
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

/** The DataStore file's name; released installs keep their settings and opened doors in it. */
internal const val SETTINGS_FILE = "settings"

/** User preferences and advent progress, persisted with DataStore. */
class SettingsRepository(private val store: DataStore<Preferences>) {

    constructor(context: Context) : this(context.openPreferences(SETTINGS_FILE))

    private val sleepsModeKey = booleanPreferencesKey("sleeps_mode")
    private val musicEnabledKey = booleanPreferencesKey("music_enabled")
    private val reminderPromptDismissedKey = booleanPreferencesKey("reminder_prompt_dismissed")

    // Opened doors are stored per year so the calendar starts fresh every December.
    private fun openedDoorsKey(year: Int) = stringSetPreferencesKey("advent_opened_$year")

    // The plans the family has done, per year like the doors.
    private fun donePlansKey(year: Int) = stringSetPreferencesKey("advent_done_$year")

    val sleepsMode: Flow<Boolean> = store.data.map { it[sleepsModeKey] ?: false }

    val musicEnabled: Flow<Boolean> = store.data.map { it[musicEnabledKey] ?: false }

    /** The "shall we remind you?" card was answered (or the permission denied): don't ask again. */
    val reminderPromptDismissed: Flow<Boolean> = store.data.map { it[reminderPromptDismissedKey] ?: false }

    suspend fun dismissReminderPrompt() {
        store.edit { it[reminderPromptDismissedKey] = true }
    }

    fun openedDoors(year: Int): Flow<Set<Int>> = store.data.map { prefs ->
        prefs[openedDoorsKey(year)].orEmpty().mapNotNull { it.toIntOrNull() }.toSet()
    }

    /** The doors whose plan was marked as done. */
    fun donePlans(year: Int): Flow<Set<Int>> = store.data.map { prefs ->
        prefs[donePlansKey(year)].orEmpty().mapNotNull { it.toIntOrNull() }.toSet()
    }

    suspend fun setPlanDone(year: Int, door: Int, done: Boolean) {
        store.edit {
            val before = it[donePlansKey(year)].orEmpty()
            it[donePlansKey(year)] = if (done) before + door.toString() else before - door.toString()
        }
    }

    suspend fun setSleepsMode(enabled: Boolean) {
        store.edit { it[sleepsModeKey] = enabled }
    }

    suspend fun setMusicEnabled(enabled: Boolean) {
        store.edit { it[musicEnabledKey] = enabled }
    }

    suspend fun markDoorOpened(year: Int, door: Int) {
        store.edit { it[openedDoorsKey(year)] = it[openedDoorsKey(year)].orEmpty() + door.toString() }
    }
}
