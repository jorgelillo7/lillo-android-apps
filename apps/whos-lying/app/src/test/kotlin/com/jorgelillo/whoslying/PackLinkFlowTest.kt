package com.jorgelillo.whoslying

import android.content.Intent
import android.net.Uri
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.whoslying.domain.Entry
import com.jorgelillo.whoslying.domain.PackShare
import com.jorgelillo.whoslying.domain.WordPack
import kotlin.test.assertEquals
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/**
 * A pack link opened from a chat starts the real MainActivity, which saves the pack as one of the
 * group's own and shows the packs. One test per class: the DataStore file opens once per process.
 */
@OptIn(ExperimentalTestApi::class)
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7)
class PackLinkFlowTest {
    @get:Rule
    val compose = createEmptyComposeRule()

    private val pack = WordPack(
        "custom-sent",
        "Class 3B",
        "🏫",
        listOf(Entry("Desk", listOf("Table")), Entry("Chalk"), Entry("Bell"))
    )

    @Test
    fun aPackLinkOpenedFromAChatIsSavedAndShown() {
        val app = ApplicationProvider.getApplicationContext<WhosLyingApplication>()
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(PackShare.link(pack))).setClass(app, MainActivity::class.java)
        ActivityScenario.launch<MainActivity>(intent).use {
            compose.waitUntilExactlyOneExists(hasTestTag("import_pack"), TIMEOUT)
            compose.waitUntilAtLeastOneExists(hasText("Class 3B"), TIMEOUT)
            val saved = runBlocking { app.repository.state.first { it.customPacks.isNotEmpty() } }
            assertEquals(listOf(pack.entries), saved.customPacks.map { it.entries })
            assertEquals(true, saved.customPacks.single().custom)
        }
    }

    private companion object {
        const val TIMEOUT = 30_000L
    }
}
