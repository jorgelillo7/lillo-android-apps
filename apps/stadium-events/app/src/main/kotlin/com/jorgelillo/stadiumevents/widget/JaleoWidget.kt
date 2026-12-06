package com.jorgelillo.stadiumevents.widget

import android.content.Context
import android.content.res.Configuration
import android.os.Build
import androidx.annotation.DrawableRes
import androidx.compose.runtime.Composable
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.ImageProvider
import androidx.glance.action.actionStartActivity
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetReceiver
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
import kotlinx.coroutines.flow.first

/**
 * Home-screen widget with tomorrow's answer (today's on an event day, until about three hours after
 * its start), for people who never open the app. Recomputed every 30 minutes from the copy on the
 * phone (so it moves on at midnight) and after every download. Its look follows the phone's mode.
 */
class JaleoWidget : GlanceAppWidget() {

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val app = context.applicationContext as StadiumEventsApplication
        val content = widgetText(context, app.repository.state.first(), LocalDateTime.now(app.clock))
        provideContent { WidgetContent(content) }
    }
}

/** What the widget says, and its background ([widgetBackground]). */
internal data class WidgetText(val label: String, val headline: String, val line: String, val background: Int)

/** The widget's content for the copy on the phone at [now] (Jaleo.headline). */
internal fun widgetText(context: Context, state: AppState, now: LocalDateTime): WidgetText {
    val texts = JaleoTexts(context.resources)
    fun background(answer: WidgetAnswer) = widgetBackground(context, answer)
    val answer = Jaleo.headline(state.feed.events, now)
    val label = context.getString(
        if (answer.date == now.toLocalDate()) R.string.widget_today else R.string.widget_tomorrow
    )
    return when {
        state.fetchedAt == null -> WidgetText(
            context.getString(R.string.widget_name),
            context.getString(R.string.widget_empty),
            "",
            background(WidgetAnswer.CALM)
        )

        answer is Day.Busy -> WidgetText(
            label,
            if (answer.maybe) {
                context.getString(R.string.widget_maybe, texts.kind(answer.event).lowercase())
            } else {
                texts.what(answer.event)
            },
            texts.title(answer.event),
            background(if (answer.event.level == Level.MAX) WidgetAnswer.MAX else WidgetAnswer.BUSY)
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

@Composable
internal fun WidgetContent(text: WidgetText) {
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
        Text(text.label, style = TextStyle(color = ink, fontSize = 16.sp, fontWeight = FontWeight.Bold))
        Text(
            text.headline,
            style = TextStyle(color = ink, fontSize = 24.sp, fontWeight = FontWeight.Bold),
            maxLines = 2
        )
        if (text.line.isNotEmpty()) {
            Text(text.line, style = TextStyle(color = ink, fontSize = 15.sp), maxLines = 2)
        }
    }
}

class JaleoWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = JaleoWidget()
}

suspend fun updateJaleoWidgets(context: Context) {
    JaleoWidget().updateAll(context)
}
