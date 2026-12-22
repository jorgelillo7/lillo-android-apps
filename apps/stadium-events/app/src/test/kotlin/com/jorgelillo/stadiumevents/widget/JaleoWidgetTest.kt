package com.jorgelillo.stadiumevents.widget

import android.app.Application
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.view.View
import android.widget.FrameLayout
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.glance.appwidget.ExperimentalGlanceRemoteViewsApi
import androidx.glance.appwidget.GlanceRemoteViews
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.github.takahirom.roborazzi.captureRoboImage
import com.jorgelillo.core.screenshottesting.LilloRoborazziOptions
import com.jorgelillo.stadiumevents.R
import com.jorgelillo.stadiumevents.SampleFeed
import com.jorgelillo.stadiumevents.domain.AppState
import java.time.LocalDate
import java.time.LocalDateTime
import kotlin.test.assertEquals
import kotlinx.coroutines.runBlocking
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/**
 * The widget's content in every state, and its look on a light and a dark phone. The images are the
 * RemoteViews a launcher would show, applied to a view. The sample feed is around Tuesday 24 November
 * 2026: the Viking match (max, 21:00) is on Wednesday 25.
 */
@RunWith(AndroidJUnit4::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class JaleoWidgetTest {
    private val context: Context = ApplicationProvider.getApplicationContext()
    private val feedDay = LocalDate.of(2026, 11, 24)
    private val downloaded = AppState(SampleFeed.feed(feedDay), fetchedAt = 1L)
    private val matchDay = feedDay.plusDays(1)

    private fun text(state: AppState, now: LocalDateTime) = widgetText(context, state, now)

    @Test
    fun beforeTheFirstDownloadItAsksToOpenTheApp() {
        val text = text(AppState(), feedDay.atTime(12, 0))
        assertEquals(WidgetText("Busy day?", "Open the app", "", R.drawable.widget_calm), text)
    }

    @Test
    fun aQuietTomorrowIsCalm() {
        val text = text(downloaded, matchDay.plusDays(1).atTime(12, 0))
        assertEquals(
            WidgetText("Tomorrow", "Quiet day", "Nothing at the stadium", R.drawable.widget_calm),
            text
        )
    }

    @Test
    fun aBusyTomorrowAndThenTodayUntilAboutThreeHoursAfterTheStart() {
        val tomorrow = text(downloaded, feedDay.atTime(12, 0))
        assertEquals(
            WidgetText("Tomorrow", "Match · 21:00", "Atlético – Viking FK (Champions)", R.drawable.widget_max),
            tomorrow
        )
        assertEquals("Today", text(downloaded, matchDay.atTime(9, 0)).label)
        assertEquals("Today", text(downloaded, matchDay.atTime(23, 59)).label, "until three hours after 21:00")
        assertEquals(
            WidgetText("Tomorrow", "Quiet day", "Nothing at the stadium", R.drawable.widget_calm),
            text(downloaded, matchDay.plusDays(1).atTime(0, 0))
        )
    }

    /** The Betis match is on day +11 or +12, not fixed yet. */
    @Test
    fun anUnfixedMatchIsAMaybe() {
        val text = text(downloaded, feedDay.plusDays(10).atTime(12, 0))
        assertEquals(
            WidgetText("Tomorrow", "Maybe a match", "Atlético – Betis (LaLiga)", R.drawable.widget_busy),
            text
        )
    }

    /** Android 11 and older: the text colour is fixed when drawn, so the background is too. */
    @Test
    @Config(sdk = [30], qualifiers = "+night")
    fun anOldDarkPhoneGetsTheDarkBackgroundFixedWithTheText() {
        assertEquals(R.drawable.widget_max_dark, text(downloaded, feedDay.atTime(12, 0)).background)
        assertEquals(R.drawable.widget_calm_dark, text(downloaded, matchDay.plusDays(1).atTime(12, 0)).background)
    }

    @Test
    @Config(sdk = [30])
    fun anOldLightPhoneGetsTheLightBackground() {
        assertEquals(R.drawable.widget_max, text(downloaded, feedDay.atTime(12, 0)).background)
    }

    /** Android 12 and later: the launcher swaps the background itself (drawable-night-v31). */
    @Test
    @Config(qualifiers = "+night")
    fun aNewDarkPhoneLeavesTheBackgroundToTheLauncher() {
        assertEquals(R.drawable.widget_max, text(downloaded, feedDay.atTime(12, 0)).background)
    }

    @Test fun busyLight() = shot("widget_busy_light", feedDay.plusDays(10))

    @Test
    @Config(qualifiers = "+night")
    fun busyDark() = shot("widget_busy", feedDay.plusDays(10))

    @Test fun biggestLight() = shot("widget_max_light", feedDay)

    @Test
    @Config(qualifiers = "+night")
    fun biggestDark() = shot("widget_max", feedDay)

    @Test fun calmLight() = shot("widget_calm_light", matchDay.plusDays(1))

    @Test
    @Config(qualifiers = "+night")
    fun calmDark() = shot("widget_calm", matchDay.plusDays(1))

    /** The largest font: the day, the answer and the event still fit. */
    @Test
    @Config(fontScale = 2f)
    fun busyLargeFont() = shot("widget_max_font", feedDay)

    @Test
    @Config(fontScale = 2f)
    fun maybeLargeFont() = shot("widget_busy_font", feedDay.plusDays(10))

    @Test
    @Config(fontScale = 2f)
    fun calmLargeFont() = shot("widget_calm_font", matchDay.plusDays(1))

    @OptIn(ExperimentalGlanceRemoteViewsApi::class)
    private fun shot(name: String, day: LocalDate) {
        val content = text(downloaded, day.atTime(12, 0))
        val size = DpSize(260.dp, 120.dp)
        val remoteViews = runBlocking {
            GlanceRemoteViews().compose(context, size) { WidgetContent(content) }.remoteViews
        }
        val density = context.resources.displayMetrics.density
        val width = (size.width.value * density).toInt()
        val height = (size.height.value * density).toInt()
        val host = FrameLayout(context)
        host.addView(remoteViews.apply(context, host))
        host.measure(
            View.MeasureSpec.makeMeasureSpec(width, View.MeasureSpec.EXACTLY),
            View.MeasureSpec.makeMeasureSpec(height, View.MeasureSpec.EXACTLY)
        )
        host.layout(0, 0, width, height)
        // Drawn into a bitmap: a launcher's RemoteViews have no Activity, which a view capture needs.
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        host.draw(Canvas(bitmap))
        bitmap.captureRoboImage("src/test/screenshots/$name.png", roborazziOptions = LilloRoborazziOptions)
    }
}
