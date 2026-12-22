package com.jorgelillo.core.platform

import androidx.datastore.core.CorruptionException
import androidx.datastore.core.DataStore
import androidx.datastore.core.DataStoreFactory
import androidx.datastore.core.Serializer
import androidx.test.ext.junit.runners.AndroidJUnit4
import java.io.File
import java.io.InputStream
import java.io.OutputStream
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import org.junit.runner.RunWith

/** What DataStore and [keepUnreadable] do together with a file that fails to read once, or always. */
@RunWith(AndroidJUnit4::class)
class KeepUnreadableTest {
    @get:Rule
    val folder = TemporaryFolder()

    private val file by lazy { File(folder.root, "doors") }

    /** Text whose first [failures] reads fail as DataStore reports a read cut short: as corruption. */
    private class FailingText(private var failures: Int) : Serializer<String> {
        override val defaultValue = ""

        override suspend fun readFrom(input: InputStream): String {
            if (failures-- > 0) throw CorruptionException("cut short")
            return input.readBytes().decodeToString()
        }

        override suspend fun writeTo(t: String, output: OutputStream) = output.write(t.encodeToByteArray())
    }

    private fun store(failures: Int, kept: () -> File = { file }): DataStore<String> =
        DataStoreFactory.create(FailingText(failures), keepUnreadable(kept) { "" }) { file }

    @Test
    fun aHealthyFileSurvivesAReadThatFailsOnce() = runTest {
        file.writeText("1,2,3")
        val store = store(failures = 1)
        assertEquals("1,2,3", store.data.first())
        store.updateData { "$it,4" }
        assertEquals("1,2,3,4", file.readText())
    }

    @Test
    fun aFileThatNeverReadsIsCopiedAsideAndTheStoreStartsEmpty() = runTest {
        file.writeText("broken")
        assertEquals("", store(failures = Int.MAX_VALUE).data.first())
        assertEquals("broken", File(folder.root, "doors.unreadable.1").readText())
    }

    @Test
    fun aFileThatCannotBeCopiedIsNeverOverwritten() = runTest {
        file.writeText("broken")
        val missing = File(folder.root, "missing")
        val store = store(failures = Int.MAX_VALUE, kept = { missing })
        assertFailsWith<CorruptionException> { store.data.first() }
        assertEquals("broken", file.readText())
        assertFalse(File(folder.root, "missing.unreadable.1").exists())
    }
}
