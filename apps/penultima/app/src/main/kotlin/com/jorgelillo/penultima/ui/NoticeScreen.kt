package com.jorgelillo.penultima.ui

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.jorgelillo.core.designsystem.LilloBigButton
import com.jorgelillo.core.designsystem.LilloPage
import com.jorgelillo.core.designsystem.LilloSecondaryButton
import com.jorgelillo.core.designsystem.isShortScreen
import com.jorgelillo.penultima.Notice
import com.jorgelillo.penultima.R
import com.jorgelillo.penultima.WebPage

/**
 * What is missing for the page to open: the bottle cap, one sentence, and the way on.
 * [onGetChrome] is null when there is no store to get it from, or nothing to get.
 */
@Composable
internal fun NoticeScreen(
    notice: Notice,
    onTryAgain: () -> Unit,
    onGetChrome: (() -> Unit)?,
    modifier: Modifier = Modifier
) {
    val (tag, title, text) = when (notice) {
        Notice.Offline -> Triple("notice_offline", R.string.offline_title, R.string.offline_text)
        Notice.NoBrowser -> Triple("notice_no_browser", R.string.no_browser_title, R.string.no_browser_text)
    }
    LilloPage(
        title = null,
        onBack = null,
        modifier = modifier.testTag(tag),
        sideActionsWhenShort = true,
        readable = true,
        bottom = {
            LilloBigButton(stringResource(R.string.try_again), onTryAgain, Modifier.testTag("try_again"))
            if (onGetChrome != null) {
                Spacer(Modifier.height(12.dp))
                LilloSecondaryButton(stringResource(R.string.get_chrome), onGetChrome, Modifier.testTag("get_chrome"))
            }
        }
    ) {
        Column(
            Modifier.fillMaxSize().verticalScroll(rememberScrollState()),
            verticalArrangement = Arrangement.Center,
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Image(
                painterResource(R.drawable.splash),
                contentDescription = null,
                modifier = Modifier.size(if (isShortScreen()) 96.dp else 160.dp)
            )
            Spacer(Modifier.height(20.dp))
            Text(
                stringResource(title),
                style = MaterialTheme.typography.headlineMedium,
                color = MaterialTheme.colorScheme.primary,
                textAlign = TextAlign.Center
            )
            Spacer(Modifier.height(12.dp))
            Text(stringResource(text), style = MaterialTheme.typography.bodyLarge, textAlign = TextAlign.Center)
            if (notice == Notice.NoBrowser) {
                Spacer(Modifier.height(12.dp))
                Text(
                    stringResource(R.string.page_address, WebPage.START),
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    textAlign = TextAlign.Center
                )
            }
        }
    }
}
