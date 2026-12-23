package com.jorgelillo.stadiumevents.ui

import android.app.Application
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollTo
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.platform.WidgetOffer
import com.jorgelillo.core.screenshottesting.FoldableQualifiers
import com.jorgelillo.core.screenshottesting.captureScreenWithSheet
import com.jorgelillo.core.screenshottesting.captureScreenshot
import com.jorgelillo.stadiumevents.SampleFeed
import com.jorgelillo.stadiumevents.domain.AppState
import com.jorgelillo.stadiumevents.ui.theme.DarkPalette
import com.jorgelillo.stadiumevents.ui.theme.JaleoDark
import com.jorgelillo.stadiumevents.ui.theme.JaleoLight
import com.jorgelillo.stadiumevents.ui.theme.JaleoPalette
import com.jorgelillo.stadiumevents.ui.theme.LightPalette
import java.time.LocalDate
import java.time.ZoneId
import java.time.ZonedDateTime
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/** Fixed dates and time zone, so the screen looks the same every day the tests run, on any machine. */
@RunWith(AndroidJUnit4::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
// A bare Application: the app's own onCreate (WorkManager, downloads) has no place in a screenshot.
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class JaleoScreenshotTest {
    @get:Rule
    val compose = createComposeRule()

    private val madrid = ZoneId.of("Europe/Madrid")
    private val today = LocalDate.of(2026, 11, 24)
    private val checked = ZonedDateTime.of(2026, 11, 24, 8, 5, 0, 0, madrid).toInstant().toEpochMilli()

    private fun state(day: LocalDate = today, fetched: Boolean = true, offline: Boolean = false) = JaleoUiState.from(
        AppState(SampleFeed.feed(today), fetchedAt = if (fetched) checked else null),
        day,
        offline = offline
    ).copy(zone = madrid)

    private fun shot(
        name: String,
        state: JaleoUiState,
        dark: Boolean = false,
        widget: WidgetOffer? = null,
        remindersOff: Boolean = false,
        scrollTo: String? = if (widget != null) "widget_card" else null
    ) {
        val palette: JaleoPalette = if (dark) DarkPalette else LightPalette
        compose.captureScreenshot(
            name,
            beforeCapture = {
                if (scrollTo != null) {
                    // Finding a node waits for idle, which a frozen clock never reaches: run it for the scroll.
                    mainClock.autoAdvance = true
                    onNodeWithTag(scrollTo).performScrollTo()
                    mainClock.autoAdvance = false
                }
            }
        ) {
            LilloTheme(if (dark) JaleoDark else JaleoLight) {
                if (widget == null) {
                    JaleoScreen(state, palette, onAbout = {}, onRetry = {}, remindersOff = remindersOff)
                } else {
                    JaleoScreen(state, palette, onAbout = {}, onRetry = {}, widget = widget)
                }
            }
        }
    }

    // The launcher accepts requests: a button, and the way by hand in case it drops the request.
    @Test fun widgetOffered() = shot("widget_offer", state(), widget = WidgetOffer(placed = false, pinnable = true))

    @Test
    @Config(qualifiers = "+land")
    fun widgetOfferedLandscape() =
        shot("widget_offer_landscape", state(), widget = WidgetOffer(placed = false, pinnable = true))

    // MIUI and other launchers that refuse requests: only the way by hand, never nothing.
    @Test fun widgetByHand() = shot("widget_by_hand", state(), widget = WidgetOffer(placed = false, pinnable = false))

    @Test
    @Config(qualifiers = "+land")
    fun widgetByHandLandscape() =
        shot("widget_by_hand_landscape", state(), widget = WidgetOffer(placed = false, pinnable = false))

    @Test fun busyTomorrow() = shot("busy", state())

    @Test
    @Config(qualifiers = "+land")
    fun busyTomorrowLandscape() = shot("busy_landscape", state())

    @Test fun quietTomorrow() = shot("calm", state(day = today.plusDays(3)))

    @Test
    @Config(qualifiers = "+land")
    fun quietTomorrowLandscape() = shot("calm_landscape", state(day = today.plusDays(3)))

    /** The event day: today's answer first, then tomorrow's. */
    @Test fun busyToday() = shot("today", state(day = today.plusDays(1)))

    @Test
    @Config(qualifiers = "+land")
    fun busyTodayLandscape() = shot("today_landscape", state(day = today.plusDays(1)))

    /** The notifications were refused: the calm card says so and offers the settings. */
    @Test fun remindersOff() = shot("reminders_off", state(day = today.plusDays(3)), remindersOff = true)

    @Test
    @Config(qualifiers = "+land")
    fun remindersOffLandscape() = shot(
        "reminders_off_landscape",
        state(day = today.plusDays(3)),
        remindersOff = true,
        scrollTo = "reminders_on"
    )

    @Test fun maybeTomorrow() = shot("maybe", state(day = today.plusDays(10)))

    @Test
    @Config(qualifiers = "+land")
    fun maybeTomorrowLandscape() = shot("maybe_landscape", state(day = today.plusDays(10)))

    @Test fun biggestDay() = shot("final", state(day = today.plusDays(192)))

    @Test
    @Config(qualifiers = "+land")
    fun biggestDayLandscape() = shot("final_landscape", state(day = today.plusDays(192)))

    /** The first open, still downloading. */
    @Test fun firstOpenLoading() = shot("loading", state(fetched = false))

    @Test
    @Config(qualifiers = "+land")
    fun firstOpenLoadingLandscape() = shot("loading_landscape", state(fetched = false))

    @Test fun firstOpenOffline() = shot("offline", state(fetched = false, offline = true))

    @Test
    @Config(qualifiers = "+land")
    fun firstOpenOfflineLandscape() = shot("offline_landscape", state(fetched = false, offline = true))

    @Test fun darkMode() = shot("busy_dark", state(), dark = true)

    @Test
    @Config(qualifiers = "+land")
    fun darkModeLandscape() = shot("busy_dark_landscape", state(), dark = true)

    @Test
    @Config(qualifiers = "+es")
    fun busyTomorrowInSpanish() = shot("busy_es", state())

    @Test
    @Config(qualifiers = "+es-land")
    fun busyTomorrowInSpanishLandscape() = shot("busy_es_landscape", state())

    // The largest font size Android offers: many of the neighbours use it.
    @Test
    @Config(fontScale = 2f)
    fun busyLargeFont() = shot("busy_font", state())

    @Test
    @Config(qualifiers = "+land", fontScale = 2f)
    fun busyLargeFontLandscape() = shot("busy_font_landscape", state())

    @Test
    @Config(fontScale = 2f)
    fun todayLargeFont() = shot("today_font", state(day = today.plusDays(1)))

    @Test
    @Config(qualifiers = "+land", fontScale = 2f)
    fun todayLargeFontLandscape() = shot("today_font_landscape", state(day = today.plusDays(1)))

    @Test
    @Config(fontScale = 2f)
    fun remindersOffLargeFont() = shot("reminders_off_font", state(day = today.plusDays(3)), remindersOff = true)

    @Test
    @Config(qualifiers = "+land", fontScale = 2f)
    fun remindersOffLargeFontLandscape() = shot(
        "reminders_off_font_landscape",
        state(day = today.plusDays(3)),
        remindersOff = true,
        scrollTo = "reminders_on"
    )

    /** A quiet day from a copy over two days old. */
    @Test fun staleCopy() = shot("stale", state(day = today.plusDays(3)).copy(stale = true))

    @Test
    @Config(qualifiers = "+land")
    fun staleCopyLandscape() =
        shot("stale_landscape", state(day = today.plusDays(3)).copy(stale = true), scrollTo = "check_again")

    @Test fun staleCopyDark() = shot("stale_dark", state(day = today.plusDays(3)).copy(stale = true), dark = true)

    @Test
    @Config(qualifiers = "+es", fontScale = 2f)
    fun staleCopyLargeFont() =
        shot("stale_font", state(day = today.plusDays(3)).copy(stale = true), scrollTo = "check_again")

    private fun sheet(name: String, dark: Boolean = false) {
        val state = state().let { s ->
            val first = s.upcoming.first()
            val page = "https://www.riyadhairmetropolitano.com/eventos/betis"
            s.copy(upcoming = listOf(first.copy(event = first.event.copy(url = page))))
        }
        compose.captureScreenWithSheet(name, {
            onNodeWithTag("upcoming_${state.upcoming.first().event.id}").performScrollTo().performClick()
        }) {
            LilloTheme(if (dark) JaleoDark else JaleoLight) {
                JaleoScreen(state, if (dark) DarkPalette else LightPalette, onAbout = {}, onRetry = {})
            }
        }
    }

    @Test fun eventSheet() = sheet("event_sheet")

    @Test fun eventSheetDark() = sheet("event_sheet_dark", dark = true)

    @Test
    @Config(qualifiers = "+land")
    fun eventSheetLandscape() = sheet("event_sheet_landscape")

    @Test
    @Config(qualifiers = "+es", fontScale = 2f)
    fun eventSheetLargeFont() = sheet("event_sheet_font")

    @Test
    @Config(qualifiers = FoldableQualifiers.INNER_SQUARE)
    fun busyOnASquareInnerScreen() = shot("busy_fold_square", state())

    @Test
    @Config(qualifiers = FoldableQualifiers.OUTER)
    fun busyOnAFoldsOuterScreen() = shot("busy_fold_outer", state())
}
