package com.jorgelillo.christmascountdown.ui

import android.app.Application
import android.content.Context
import android.content.res.Configuration
import android.content.res.Resources
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.jorgelillo.christmascountdown.domain.ChristmasCountdown
import com.jorgelillo.christmascountdown.domain.CountdownState
import com.jorgelillo.christmascountdown.widget.WidgetFace
import com.jorgelillo.christmascountdown.widget.waitingDoor
import com.jorgelillo.christmascountdown.widget.widgetFace
import java.time.LocalDate
import java.time.ZoneId
import java.time.ZonedDateTime
import java.util.Locale
import kotlin.test.assertEquals
import kotlin.test.assertNull
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** The texts built from the countdown outside the screen: the shared message and the home-screen widget. */
@RunWith(AndroidJUnit4::class)
@Config(application = Application::class)
class ShareAndWidgetTextTest {
    private val context: Context = ApplicationProvider.getApplicationContext()
    private val english: Resources = context.resources
    private val spanish: Resources = context.createConfigurationContext(
        Configuration(context.resources.configuration).apply { setLocale(Locale.forLanguageTag("es-ES")) }
    ).resources

    private fun at(month: Int, day: Int, hour: Int, minute: Int = 0): CountdownState =
        ChristmasCountdown.stateAt(ZonedDateTime.of(2026, month, day, hour, minute, 0, 0, ZoneId.of("Europe/Madrid")))

    @Test
    fun theSharedMessageFollowsTheModeAndTheTimeLeft() {
        assertEquals("Christmas in 81 days and 15 hours! 🎄", shareMessage(english, at(10, 4, 10), sleepsMode = false))
        assertEquals("Christmas in 2 days! 🎄", shareMessage(english, at(12, 23, 0), sleepsMode = false))
        assertEquals("Christmas in 1 hour! 🎄", shareMessage(english, at(12, 24, 22, 30), sleepsMode = false))
        assertEquals(
            "Christmas in less than an hour! 🎄",
            shareMessage(english, at(12, 24, 23, 30), sleepsMode = false)
        )
        assertEquals("Only 1 sleep until Christmas! 🎄", shareMessage(english, at(12, 24, 10), sleepsMode = true))
        assertEquals("Merry Christmas! 🎄", shareMessage(english, at(12, 25, 10), sleepsMode = true))
        assertEquals("¡Solo quedan 2 noches para Navidad! 🎄", shareMessage(spanish, at(12, 23, 10), sleepsMode = true))
    }

    @Test
    fun thePictureSaysTheNumberOnScreen() {
        fun card(state: CountdownState, sleeps: Boolean, resources: Resources = english) =
            shareCardTexts(resources, state, sleeps).let { it.number to it.line }
        assertEquals("18" to "days until Christmas", card(at(12, 6, 10), sleeps = false))
        assertEquals("1" to "sleep until Christmas", card(at(12, 24, 10), sleeps = true))
        assertEquals("14" to "hours until Christmas", card(at(12, 24, 10, 30), sleeps = false))
        assertEquals("1" to "día para Navidad", card(at(12, 23, 12), sleeps = false, spanish))
        assertEquals(null to "Merry Christmas!", card(at(12, 25, 9), sleeps = false))
    }

    /** From 1 to 24 December, until it is opened. */
    @Test
    fun theWidgetSaysWhichDoorWaits() {
        fun day(month: Int, day: Int) = LocalDate.of(2026, month, day)
        assertEquals(22, waitingDoor(day(12, 22), openedDoors = (1..21).toSet()))
        assertNull(waitingDoor(day(12, 22), openedDoors = setOf(22)))
        assertEquals(1, waitingDoor(day(12, 1), emptySet()))
        assertEquals(24, waitingDoor(day(12, 24), emptySet()))
        assertNull(waitingDoor(day(12, 25), emptySet()))
        assertNull(waitingDoor(day(11, 30), emptySet()))
    }

    @Test
    fun theWidgetShowsDaysOrSleepsAndTheHoursOnChristmasEve() {
        assertEquals(WidgetFace("18", "days to go"), widgetFace(english, at(12, 6, 10), sleepsMode = false))
        assertEquals(WidgetFace("19", "sleeps left"), widgetFace(english, at(12, 6, 10), sleepsMode = true))
        assertEquals(WidgetFace("1", "day to go"), widgetFace(english, at(12, 23, 12), sleepsMode = false))
        // Christmas Eve in time mode: hours, rounded up, never "0 days".
        assertEquals(WidgetFace("14", "hours to go"), widgetFace(english, at(12, 24, 10, 30), sleepsMode = false))
        assertEquals(WidgetFace("1", "hour to go"), widgetFace(english, at(12, 24, 23, 30), sleepsMode = false))
        assertEquals(WidgetFace("1", "sleep left"), widgetFace(english, at(12, 24, 10), sleepsMode = true))
        assertEquals(WidgetFace("14", "horas"), widgetFace(spanish, at(12, 24, 10, 30), sleepsMode = false))
        assertEquals(WidgetFace("🎄", "Merry Christmas!"), widgetFace(english, at(12, 25, 10), sleepsMode = false))
    }
}
