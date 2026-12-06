package com.jorgelillo.core.designsystem

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp

/**
 * A share link handed to another phone: the link's QR code with [qrHelp] under it when [showQr]
 * (the link is short enough to scan off a screen), then the [sendLabel] button that calls [onSend].
 * [qrTag] and [sendTag] are the test tags of the QR code and the button.
 */
@Composable
fun LilloShareLink(
    link: String,
    showQr: Boolean,
    qrHelp: String,
    sendLabel: String,
    onSend: () -> Unit,
    qrTag: String,
    sendTag: String,
    modifier: Modifier = Modifier
) {
    Column(
        modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        if (showQr) {
            LilloQrCode(link, Modifier.testTag(qrTag))
            Text(
                qrHelp,
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center
            )
        }
        LilloBigButton(sendLabel, onSend, modifier = Modifier.testTag(sendTag))
    }
}
