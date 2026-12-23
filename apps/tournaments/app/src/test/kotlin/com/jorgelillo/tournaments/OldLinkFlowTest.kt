package com.jorgelillo.tournaments

import android.content.Intent
import android.net.Uri
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.tournaments.domain.Format
import com.jorgelillo.tournaments.domain.Share
import com.jorgelillo.tournaments.domain.Tournaments
import kotlin.test.assertEquals
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** Android delivers a link again when it recreates the app or reopens it from Recents: it was already taken. */
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7)
class OldLinkFlowTest {
    @get:Rule
    val compose = createEmptyComposeRule()

    private val app = ApplicationProvider.getApplicationContext<TournamentsApplication>()

    private fun opening(id: String): Intent {
        val cup = Tournaments.create(id, "Cup $id", 20_000, listOf("Ann", "Bob"), Format.ELIMINATION)
        return Intent(Intent.ACTION_VIEW, Uri.parse(Share.link(cup))).setClass(app, MainActivity::class.java)
    }

    /** What is stored once the app has done what it was asked, waiting for its own main thread first. */
    private fun ids(): List<String> {
        compose.waitForIdle()
        return runBlocking { app.repository.state.first().tournaments.map { it.id } }
    }

    /** Links are imported in the order they come: once a later one is stored, an earlier one would be too. */
    private fun ActivityScenario<MainActivity>.onlyTheNextLinkIsImported() {
        compose.waitForIdle()
        onActivity { InstrumentationRegistry.getInstrumentation().callActivityOnNewIntent(it, opening("next")) }
        compose.waitUntil(TIMEOUT) { "next" in ids() }
        assertEquals(listOf("next"), ids())
    }

    @Test
    fun aDeletedTournamentStaysDeletedWhenTheAppIsRecreated() {
        ActivityScenario.launch<MainActivity>(opening("old")).use { activity ->
            compose.waitUntil(TIMEOUT) { ids() == listOf("old") }
            runBlocking { app.repository.update { it.delete("old") } }
            activity.recreate()
            activity.onlyTheNextLinkIsImported()
        }
    }

    @Test
    fun aLinkIsNotImportedAgainFromRecents() {
        val reopened = opening("old").addFlags(Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY)
        ActivityScenario.launch<MainActivity>(reopened).use { it.onlyTheNextLinkIsImported() }
    }

    private companion object {
        const val TIMEOUT = 30_000L
    }
}
