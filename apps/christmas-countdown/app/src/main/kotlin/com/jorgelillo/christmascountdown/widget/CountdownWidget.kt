package com.jorgelillo.christmascountdown.widget

import android.content.Context
import android.content.Intent
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.ImageProvider
import androidx.glance.LocalContext
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.action.actionStartActivity
import androidx.glance.appwidget.provideContent
import androidx.glance.appwidget.updateAll
import androidx.glance.background
import androidx.glance.layout.Alignment
import androidx.glance.layout.Column
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.padding
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextAlign
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import com.jorgelillo.christmascountdown.ChristmasCountdownApplication
import com.jorgelillo.christmascountdown.MainActivity
import com.jorgelillo.christmascountdown.R
import com.jorgelillo.christmascountdown.domain.ChristmasCountdown
import com.jorgelillo.christmascountdown.reminders.SeasonNotifications
import kotlinx.coroutines.flow.first

/** Home-screen widget with the days (or sleeps) left. Refreshed every 30 minutes and on app changes. */
class CountdownWidget : GlanceAppWidget() {

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val app = context.applicationContext as ChristmasCountdownApplication
        val now = app.now()
        val state = ChristmasCountdown.stateAt(now)
        val storedMode = app.settings.sleepsMode.first()
        val openedDoors = app.settings.openedDoors(now.year)
        val storedDoors = openedDoors.first()
        provideContent {
            // Collected here: an update within Glance's session (some 45 s) only recomposes this block.
            val sleepsMode by app.settings.sleepsMode.collectAsState(storedMode)
            val face = widgetFace(context.resources, state, sleepsMode)
            val opened by openedDoors.collectAsState(storedDoors)
            WidgetContent(face.value, face.label, waitingDoor(now.toLocalDate(), opened))
        }
    }
}

@Composable
private fun WidgetContent(value: String, label: String, door: Int?) {
    val context = LocalContext.current
    val open = Intent(context, MainActivity::class.java)
        .putExtra(SeasonNotifications.EXTRA_OPEN_ADVENT, door != null)
        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
    val gold = ColorProvider(Color(0xFFFFC857))
    val white = ColorProvider(Color.White)
    Column(
        modifier = GlanceModifier
            .fillMaxSize()
            .background(ImageProvider(R.drawable.widget_background))
            .clickable(actionStartActivity(open))
            .padding(12.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalAlignment = Alignment.CenterVertically
    ) {
        if (door == null) {
            Text(text = "🎄", style = TextStyle(fontSize = 18.sp))
        } else {
            // Today's door waits: said where the tree was, and a tap goes to it.
            Text(
                text = context.getString(R.string.widget_door, door),
                style = TextStyle(color = gold, fontSize = 14.sp, fontWeight = FontWeight.Bold)
            )
        }
        Text(text = value, style = TextStyle(color = white, fontSize = 40.sp, fontWeight = FontWeight.Bold))
        Text(
            text = label,
            style = TextStyle(color = gold, fontSize = 13.sp, textAlign = TextAlign.Center)
        )
    }
}

class CountdownWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = CountdownWidget()
}

suspend fun updateCountdownWidgets(context: Context) {
    CountdownWidget().updateAll(context)
}
