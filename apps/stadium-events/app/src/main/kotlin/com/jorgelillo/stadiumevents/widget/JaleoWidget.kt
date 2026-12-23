package com.jorgelillo.stadiumevents.widget

import android.content.Context
import android.content.res.Configuration
import android.os.Build
import android.util.TypedValue
import androidx.annotation.DrawableRes
import androidx.compose.runtime.Composable
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.TextUnit
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.ImageProvider
import androidx.glance.LocalContext
import androidx.glance.LocalSize
import androidx.glance.action.actionStartActivity
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.provideContent
import androidx.glance.appwidget.updateAll
import androidx.glance.background
import androidx.glance.color.ColorProvider
import androidx.glance.layout.Alignment
import androidx.glance.layout.Column
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.padding
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import com.jorgelillo.stadiumevents.MainActivity
import com.jorgelillo.stadiumevents.R
import com.jorgelillo.stadiumevents.StadiumEventsApplication
import com.jorgelillo.stadiumevents.domain.AppState
import com.jorgelillo.stadiumevents.domain.Day
import com.jorgelillo.stadiumevents.domain.Jaleo
import com.jorgelillo.stadiumevents.domain.Level
import com.jorgelillo.stadiumevents.ui.JaleoTexts
import com.jorgelillo.stadiumevents.ui.theme.DarkPalette
import com.jorgelillo.stadiumevents.ui.theme.Ink
import java.time.LocalDateTime
import java.time.ZoneId
import kotlinx.coroutines.flow.first

/**
 * Home-screen widget with tomorrow's answer (today's on an event day, until about three hours after
 * its start), for people who never open the app. Recomputed every 30 minutes from the copy on the
 * phone (so it moves on at midnight) and after every download. Its look follows the phone's mode.
 */
class JaleoWidget : GlanceAppWidget() {
    override val sizeMode = SizeMode.Responsive(setOf(COMPACT, FULL))

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val app = context.applicationContext as StadiumEventsApplication
        val content = widgetText(context, app.repository.state.first(), LocalDateTime.now(app.clock), app.clock.zone)
        provideContent { WidgetContent(content) }
    }
}

/** One row of the launcher's grid: the day and the answer. From two rows on, the event too. */
internal val COMPACT = DpSize(110.dp, 60.dp)
internal val FULL = DpSize(110.dp, 100.dp)

/** What the widget says, and its background ([widgetBackground]). [shortLabel] and [short]: where it is one row high. */
internal data class WidgetText(
    val label: String,
    val headline: String,
    val line: String,
    val background: Int,
    val shortLabel: String = label,
    val short: String = headline
)

/** The widget's content for the copy on the phone at [now] (Jaleo.headline). */
internal fun widgetText(
    context: Context,
    state: AppState,
    now: LocalDateTime,
    zone: ZoneId = ZoneId.systemDefault()
): WidgetText {
    val texts = JaleoTexts(context.resources)
    fun background(answer: WidgetAnswer) = widgetBackground(context, answer)
    val answer = Jaleo.headline(state.feed.events, now)
    val label = context.getString(
        if (answer.date == now.toLocalDate()) R.string.widget_today else R.string.widget_tomorrow
    )
    val fetchedAt = state.fetchedAt
    return when {
        fetchedAt == null -> WidgetText(
            context.getString(R.string.widget_name),
            context.getString(R.string.widget_empty),
            "",
            background(WidgetAnswer.CALM)
        )

        answer is Day.Busy -> WidgetText(
            label,
            if (answer.maybe) texts.maybe(answer.event) else texts.what(answer.event),
            texts.title(answer.event),
            background(if (answer.event.level == Level.MAX) WidgetAnswer.MAX else WidgetAnswer.BUSY),
            shortLabel = Jaleo.shownTime(answer.event.time)?.let { context.getString(R.string.what_at, label, it) }
                ?: label,
            short = if (answer.maybe) texts.maybeShort(answer.event) else texts.kind(answer.event)
        )

        // An old copy may lack what was announced since: it doubts and says since when, at every size.
        Jaleo.stale(fetchedAt, now.atZone(zone).toInstant().toEpochMilli()) -> WidgetText(
            label,
            context.getString(R.string.widget_calm_stale),
            context.getString(R.string.widget_stale, texts.checkedDay(fetchedAt, now.toLocalDate(), zone)),
            background(WidgetAnswer.CALM),
            short = context.getString(R.string.widget_stale_short)
        )

        else -> WidgetText(
            label,
            context.getString(R.string.widget_calm),
            context.getString(R.string.widget_calm_line),
            background(WidgetAnswer.CALM)
        )
    }
}

/** The answer's colour on the widget, with its light and dark backgrounds. */
internal enum class WidgetAnswer(@param:DrawableRes val light: Int, @param:DrawableRes val dark: Int) {
    BUSY(R.drawable.widget_busy, R.drawable.widget_busy_dark),
    MAX(R.drawable.widget_max, R.drawable.widget_max_dark),
    CALM(R.drawable.widget_calm, R.drawable.widget_calm_dark)
}

/**
 * From Android 12 the launcher swaps the background (drawable-night-v31) and the text colour live
 * when the phone's mode changes. Before, Glance fixes the text colour when it draws the widget, so
 * the background is fixed with it: the dark one when the phone is dark now, until the next update.
 */
internal fun widgetBackground(context: Context, answer: WidgetAnswer): Int {
    val night = context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK ==
        Configuration.UI_MODE_NIGHT_YES
    return if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S && night) answer.dark else answer.light
}

/**
 * How far the phone's font size enlarges the widget's text: its height is fixed, and past this a
 * two-word answer wraps and its second line, or the event's name, falls outside.
 */
private const val MAX_TEXT_SCALE = 1.2f

/** [size] sp, or less where the phone's font size would draw it over [MAX_TEXT_SCALE] times larger. */
private fun Context.widgetSp(size: Float, scale: Float = MAX_TEXT_SCALE): TextUnit {
    val metrics = resources.displayMetrics
    var sp = size
    // Android 14 enlarges small text more than large text, so one division is not exact: a few settle it.
    repeat(5) {
        val drawn = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, sp, metrics) / metrics.density
        sp *= minOf(1f, size * scale / drawn)
    }
    return sp.sp
}

@Composable
internal fun WidgetContent(text: WidgetText) {
    val context = LocalContext.current
    if (LocalSize.current.height < FULL.height) return CompactContent(text)
    // Ink on the answer colours; the dark look's text on the night backgrounds (widgetBackground).
    val ink = ColorProvider(day = Ink, night = DarkPalette.text)
    Column(
        modifier = GlanceModifier
            .fillMaxSize()
            .background(ImageProvider(text.background))
            .clickable(actionStartActivity<MainActivity>())
            .padding(14.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(text.label, style = TextStyle(color = ink, fontSize = context.widgetSp(16f), fontWeight = FontWeight.Bold))
        Text(
            text.headline,
            style = TextStyle(color = ink, fontSize = context.widgetSp(24f), fontWeight = FontWeight.Bold),
            maxLines = 2
        )
        if (text.line.isNotEmpty()) {
            Text(
                text.line,
                style = TextStyle(color = ink, fontSize = context.widgetSp(15f)),
                // Enlarged, a long title's second line would show cut in half.
                maxLines = if (context.resources.configuration.fontScale > 1f) 1 else 2
            )
        }
    }
}

/** One row high: the day over the answer, a line each, sized to fit whole in the narrowest widget ([COMPACT]). */
@Composable
private fun CompactContent(text: WidgetText) {
    val ink = ColorProvider(day = Ink, night = DarkPalette.text)
    val context = LocalContext.current
    Column(
        modifier = GlanceModifier
            .fillMaxSize()
            .background(ImageProvider(text.background))
            .clickable(actionStartActivity<MainActivity>())
            .padding(horizontal = 8.dp, vertical = 6.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text.shortLabel,
            style = TextStyle(color = ink, fontSize = context.widgetSp(12f, scale = 1f)),
            maxLines = 1
        )
        Text(
            text.short,
            style = TextStyle(color = ink, fontSize = context.widgetSp(15f, scale = 1f), fontWeight = FontWeight.Bold),
            maxLines = 1
        )
    }
}

class JaleoWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = JaleoWidget()
}

suspend fun updateJaleoWidgets(context: Context) {
    JaleoWidget().updateAll(context)
}
