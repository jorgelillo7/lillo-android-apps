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
import androidx.test.platform.app.InstrumentationRegistry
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
 * group's own and shows the packs.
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

    private val app = ApplicationProvider.getApplicationContext<WhosLyingApplication>()

    private fun opening(pack: WordPack) =
        Intent(Intent.ACTION_VIEW, Uri.parse(PackShare.link(pack))).setClass(app, MainActivity::class.java)

    /** What is stored once the app has done what it was asked, waiting for its own main thread first. */
    private fun packs(): List<String> {
        compose.waitForIdle()
        return runBlocking { app.repository.state.first().customPacks.map { it.name } }
    }

    /** Links are imported in the order they come: once a later one is stored, an earlier one would be too. */
    private fun ActivityScenario<MainActivity>.onlyTheNextLinkIsImported() {
        compose.waitForIdle()
        val next = opening(pack.copy(name = "Next"))
        onActivity { InstrumentationRegistry.getInstrumentation().callActivityOnNewIntent(it, next) }
        compose.waitUntil(TIMEOUT) { "Next" in packs() }
        assertEquals(listOf("Next"), packs())
    }

    /** Android delivers a link again when it recreates the app: it was already taken. */
    @Test
    fun aDeletedPackStaysDeletedWhenTheAppIsRecreated() {
        ActivityScenario.launch<MainActivity>(opening(pack)).use { activity ->
            compose.waitUntil(TIMEOUT) { packs() == listOf(pack.name) }
            runBlocking { app.repository.update { it.copy(customPacks = emptyList()) } }
            activity.recreate()
            activity.onlyTheNextLinkIsImported()
        }
    }

    @Test
    fun aLinkIsNotImportedAgainFromRecents() {
        val reopened = opening(pack).addFlags(Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY)
        ActivityScenario.launch<MainActivity>(reopened).use { it.onlyTheNextLinkIsImported() }
    }

    private companion object {
        const val TIMEOUT = 30_000L
    }
}
