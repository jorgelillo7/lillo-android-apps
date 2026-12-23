package com.jorgelillo.christmascountdown.ui.about

import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import com.jorgelillo.christmascountdown.BuildConfig
import com.jorgelillo.christmascountdown.R
import com.jorgelillo.christmascountdown.ui.theme.ChristmasColors
import com.jorgelillo.christmascountdown.widget.CountdownWidgetReceiver
import com.jorgelillo.core.designsystem.AboutTexts
import com.jorgelillo.core.designsystem.LilloAboutSheet
import com.jorgelillo.core.designsystem.LilloSettingRow
import com.jorgelillo.core.designsystem.LilloWidgetCard
import com.jorgelillo.core.platform.AppWidgetPins
import com.jorgelillo.core.platform.LilloLinks

val PRIVACY_POLICY_URL = LilloLinks.privacyPolicy("christmas-countdown")
val PLAY_STORE_URL = LilloLinks.playStore(BuildConfig.APPLICATION_ID)

/** The About sheet, with the reminders' state and offering the countdown widget until one is on the home screen. */
@Composable
internal fun AboutSheet(remindersOn: Boolean, onReminders: () -> Unit, onDismiss: () -> Unit) {
    val context = LocalContext.current
    val pins = remember(context) { AppWidgetPins(context, CountdownWidgetReceiver::class.java) }
    var offer by remember(pins) { mutableStateOf(pins.offer()) }
    val appName = stringResource(R.string.app_name)
    LilloAboutSheet(
        icon = painterResource(R.drawable.ic_launcher_foreground),
        iconBackground = ChristmasColors.Pine,
        containerColor = MaterialTheme.colorScheme.surfaceContainerLow,
        texts = AboutTexts(
            title = stringResource(R.string.about_title),
            versionName = BuildConfig.VERSION_NAME,
            body = stringResource(R.string.about_body)
        ),
        privacyUrl = PRIVACY_POLICY_URL,
        playStoreUrl = PLAY_STORE_URL,
        onDismiss = onDismiss,
        extra = {
            LilloSettingRow(
                stringResource(R.string.reminders_row),
                subtitle = stringResource(if (remindersOn) R.string.reminders_row_on else R.string.reminders_row_off),
                leading = "🔔",
                containerColor = MaterialTheme.colorScheme.surfaceContainerHigh,
                tag = "reminders_row",
                onClick = onReminders
            )
            if (!offer.placed) {
                LilloWidgetCard(appName, offer.pinnable, onAdd = {
                    pins.requestPin()
                    offer = pins.offer()
                })
            }
        }
    )
}
