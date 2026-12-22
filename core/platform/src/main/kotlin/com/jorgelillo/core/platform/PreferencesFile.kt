package com.jorgelillo.core.platform

import android.content.Context
import android.util.Log
import androidx.datastore.core.CorruptionException
import androidx.datastore.core.DataStore
import androidx.datastore.core.handlers.ReplaceFileCorruptionHandler
import androidx.datastore.preferences.core.PreferenceDataStoreFactory
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.emptyPreferences
import androidx.datastore.preferences.preferencesDataStoreFile
import java.io.File

/**
 * The Preferences DataStore file [name], open: create one per file, as an app singleton. A file
 * that cannot be parsed is renamed to `<file>.unreadable.N` beside it and the store starts empty;
 * without this every read of it throws, on every start.
 */
fun Context.openPreferences(name: String): DataStore<Preferences> {
    val file = { applicationContext.preferencesDataStoreFile(name) }
    return PreferenceDataStoreFactory.create(
        corruptionHandler = ReplaceFileCorruptionHandler { corruption ->
            setAside(file(), corruption)
            emptyPreferences()
        },
        produceFile = file
    )
}

/** Renames [file] out of the way; throws [corruption] if it can't, so its data is never overwritten. */
private fun setAside(file: File, corruption: CorruptionException) {
    val aside = generateSequence(1) { it + 1 }
        .map { File(file.parentFile, "${file.name}.unreadable.$it") }
        .first { !it.exists() }
    if (!file.renameTo(aside)) throw corruption
    Log.w("PreferencesFile", "${file.name} could not be read; kept as ${aside.name}")
}
