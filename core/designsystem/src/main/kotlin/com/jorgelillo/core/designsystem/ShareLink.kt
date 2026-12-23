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
 * A share link handed to another phone: the link's QR code with [qrHelp] under it when it is short
 * enough to scan off a screen ([qrMaxChars]), then the [sendLabel] button that calls [onSend] with
 * the link. Without a [link] (the other phone would refuse it), only [tooBig], which says why.
 * [qrTag], [sendTag] and [tooBigTag] are the test tags of the QR code, the button and that line.
 */
@Composable
fun LilloShareLink(
    link: String?,
    qrMaxChars: Int,
    qrHelp: String,
    sendLabel: String,
    tooBig: String,
    onSend: (String) -> Unit,
    qrTag: String,
    sendTag: String,
    tooBigTag: String,
    modifier: Modifier = Modifier
) {
    if (link == null) {
        Text(
            tooBig,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            textAlign = TextAlign.Center,
            modifier = modifier.testTag(tooBigTag)
        )
        return
    }
    Column(
        modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        if (link.length <= qrMaxChars) {
            LilloQrCode(link, Modifier.testTag(qrTag))
            Text(
                qrHelp,
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center
            )
        }
        LilloBigButton(sendLabel, { onSend(link) }, modifier = Modifier.testTag(sendTag))
    }
}
