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
import java.io.FileOutputStream
import java.io.IOException

/**
 * The Preferences DataStore file [name], open: create one per file, as an app singleton. A file
 * that cannot be parsed is copied to `<file>.unreadable.N` beside it and the store starts empty;
 * without this every read of it throws, on every start.
 */
fun Context.openPreferences(name: String): DataStore<Preferences> {
    val file = { applicationContext.preferencesDataStoreFile(name) }
    return PreferenceDataStoreFactory.create(
        corruptionHandler = keepUnreadable(file, ::emptyPreferences),
        produceFile = file
    )
}

/**
 * Copies the unreadable [file] aside before DataStore replaces it with [empty]. The original stays
 * where it is: a read cut short by the disk also arrives here as corruption, and DataStore reads the
 * file once more before replacing it, so a healthy one is kept (with a spare copy beside it).
 */
internal fun <T> keepUnreadable(file: () -> File, empty: () -> T) = ReplaceFileCorruptionHandler { corruption ->
    copyAside(file(), corruption)
    empty()
}

/** Throws [corruption] if [file] can't be copied, so its data is never overwritten. */
private fun copyAside(file: File, corruption: CorruptionException) {
    val aside = generateSequence(1) { it + 1 }
        .map { File(file.parentFile, "${file.name}.unreadable.$it") }
        .first { !it.exists() }
    try {
        FileOutputStream(aside).use { out ->
            file.inputStream().use { it.copyTo(out) }
            out.fd.sync()
        }
    } catch (failure: IOException) {
        aside.delete()
        corruption.addSuppressed(failure)
        throw corruption
    }
    Log.w("PreferencesFile", "${file.name} could not be read; kept as ${aside.name}")
}
