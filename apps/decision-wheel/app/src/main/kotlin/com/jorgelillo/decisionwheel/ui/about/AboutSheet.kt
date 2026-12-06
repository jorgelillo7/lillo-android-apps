package com.jorgelillo.decisionwheel.ui.about

import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import com.jorgelillo.core.designsystem.AboutTexts
import com.jorgelillo.core.designsystem.LilloAboutSheet
import com.jorgelillo.core.platform.LilloLinks
import com.jorgelillo.decisionwheel.BuildConfig
import com.jorgelillo.decisionwheel.R
import com.jorgelillo.decisionwheel.ui.theme.WheelColors

val PRIVACY_POLICY_URL = LilloLinks.privacyPolicy("decision-wheel")
val PLAY_STORE_URL = LilloLinks.playStore(BuildConfig.APPLICATION_ID)

@Composable
internal fun AboutSheet(onDismiss: () -> Unit) = LilloAboutSheet(
    icon = painterResource(R.drawable.ic_launcher_foreground),
    iconBackground = WheelColors.IconBackground,
    containerColor = MaterialTheme.colorScheme.surfaceContainer,
    texts = AboutTexts(
        title = stringResource(R.string.app_name),
        versionName = BuildConfig.VERSION_NAME,
        body = stringResource(R.string.about_body)
    ),
    privacyUrl = PRIVACY_POLICY_URL,
    playStoreUrl = PLAY_STORE_URL,
    onDismiss = onDismiss
)
