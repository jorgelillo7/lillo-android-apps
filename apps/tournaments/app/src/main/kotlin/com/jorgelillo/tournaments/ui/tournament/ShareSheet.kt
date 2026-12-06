package com.jorgelillo.tournaments.ui.tournament

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.jorgelillo.core.designsystem.LilloShareLink
import com.jorgelillo.core.designsystem.LilloSheet
import com.jorgelillo.core.designsystem.TestTagsAsResourceIds
import com.jorgelillo.core.platform.shareText
import com.jorgelillo.tournaments.R
import com.jorgelillo.tournaments.domain.Share
import com.jorgelillo.tournaments.domain.Tournament
import com.jorgelillo.tournaments.ui.theme.Arena

/**
 * Hand the tournament to another phone: a QR code the other phone's camera opens, or the link
 * through any chat. The whole tournament travels inside the link; nothing is uploaded.
 */
@Composable
internal fun ShareSheet(t: Tournament, exporting: Boolean, onExportImage: () -> Unit, onDismiss: () -> Unit) {
    LilloSheet(onDismiss, Arena.Raised) { ShareContent(t, exporting, onExportImage, scrolls = false) }
}

/**
 * The share sheet's content: QR code and link (or why the link can't be sent), image and CSV.
 * [scrolls] off when it already sits in a scrolling sheet ([LilloSheet]).
 */
@Composable
internal fun ShareContent(
    t: Tournament,
    exporting: Boolean,
    onExportImage: () -> Unit,
    modifier: Modifier = Modifier,
    scrolls: Boolean = true
) {
    val context = LocalContext.current
    val link = remember(t) { Share.sendableLink(t) }
    val own = if (scrolls) {
        Modifier.verticalScroll(rememberScrollState()).padding(horizontal = 20.dp).navigationBarsPadding()
    } else {
        Modifier
    }
    Column(
        modifier.fillMaxWidth().then(TestTagsAsResourceIds).then(own),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        Text(stringResource(R.string.share_title), fontSize = 22.sp, fontWeight = FontWeight.Black)
        if (link == null) {
            Text(
                stringResource(R.string.share_too_big),
                color = Arena.Muted,
                textAlign = TextAlign.Center,
                modifier = Modifier.testTag("share_too_big")
            )
        } else {
            val message = stringResource(R.string.share_message, t.name, link)
            LilloShareLink(
                link = link,
                showQr = link.length <= Share.QR_MAX_CHARS,
                qrHelp = stringResource(R.string.share_qr_help),
                sendLabel = stringResource(R.string.share_send_link),
                onSend = { context.shareText(message) },
                qrTag = "qr",
                sendTag = "send_link"
            )
        }
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.fillMaxWidth()) {
            OutlinedButton(
                onClick = onExportImage,
                enabled = !exporting,
                modifier = Modifier.weight(1f).testTag("share_image")
            ) {
                Text(stringResource(R.string.export_image_short))
            }
            OutlinedButton(onClick = { shareCsv(context, t) }, modifier = Modifier.weight(1f)) {
                Text(stringResource(R.string.export_csv_short))
            }
        }
        Text(
            stringResource(R.string.share_snapshot_note),
            color = Arena.Muted,
            textAlign = TextAlign.Center,
            fontSize = 12.sp
        )
        Spacer(Modifier.height(12.dp))
    }
}
