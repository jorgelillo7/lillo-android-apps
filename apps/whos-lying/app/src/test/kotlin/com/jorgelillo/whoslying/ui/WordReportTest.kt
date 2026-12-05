package com.jorgelillo.whoslying.ui

import android.app.Application
import androidx.test.ext.junit.runners.AndroidJUnit4
import kotlin.test.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/**
 * "Report this word" opens the Google Form prefilled. Pins the form URL and field ids copied from
 * the live form (OPERATIONS.md, "Report-a-word form"); a changed id sends reports with empty fields.
 */
@RunWith(AndroidJUnit4::class)
@Config(sdk = [36], application = Application::class)
class WordReportTest {
    @Test
    fun aReportOpensTheFormPrefilledWithTheWordAndTheReasons() {
        val url = WordReport.url("Café", "Té", "Food", "es", listOf("Too easy", "Typo"), "  hard to draw  ")

        assertEquals("docs.google.com", url.host)
        assertEquals(
            "/forms/d/e/1FAIpQLSf36XFjNcuWZLrEj4Msc01SdGrY8a-2GlxUy_DqQ-quov1dAQ/viewform",
            url.path
        )
        assertEquals("pp_url", url.getQueryParameter("usp"))
        assertEquals("Café", url.getQueryParameter("entry.753030629"))
        assertEquals("Té", url.getQueryParameter("entry.1384133815"))
        assertEquals("Food", url.getQueryParameter("entry.1887407200"))
        assertEquals("es", url.getQueryParameter("entry.755588422"))
        assertEquals("Too easy, Typo", url.getQueryParameter("entry.1131699029"))
        assertEquals("hard to draw", url.getQueryParameter("entry.1013901262"))
    }

    @Test
    fun aReportWithNoSimilarWordSendsItEmpty() {
        val url = WordReport.url("Beach", null, "Places", "en", emptyList(), "")

        assertEquals("", url.getQueryParameter("entry.1384133815"))
        assertEquals("", url.getQueryParameter("entry.1131699029"))
    }
}
