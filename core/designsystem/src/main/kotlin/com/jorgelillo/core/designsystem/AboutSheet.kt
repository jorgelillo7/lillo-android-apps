package com.jorgelillo.core.designsystem

import android.os.Build
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.BottomSheetDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.painter.Painter
import androidx.compose.ui.platform.LocalUriHandler
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp

/**
 * The app's own texts in [LilloAboutSheet]: its [title], its [versionName] (shown as "Version …")
 * and what it does ([body]). The rate and privacy labels are core's.
 */
data class AboutTexts(val title: String, val versionName: String, val body: String)

/**
 * A modal bottom sheet that opens fully expanded and scrolls its content, so every row stays
 * reachable on short screens (landscape phones, handhelds). [modifier] goes on the scrolling column.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun LilloSheet(
    onDismiss: () -> Unit,
    containerColor: Color,
    modifier: Modifier = Modifier,
    horizontalAlignment: Alignment.Horizontal = Alignment.Start,
    verticalArrangement: Arrangement.Vertical = Arrangement.spacedBy(12.dp),
    content: @Composable ColumnScope.() -> Unit
) {
    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
        containerColor = containerColor,
        modifier = TestTagsAsResourceIds,
        // Material's handle is 32dp wide; transparent padding makes it a 48dp touch target.
        dragHandle = { BottomSheetDefaults.DragHandle(Modifier.padding(horizontal = 8.dp)) }
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 24.dp)
                .padding(bottom = 32.dp)
                .then(modifier),
            horizontalAlignment = horizontalAlignment,
            verticalArrangement = verticalArrangement,
            content = content
        )
    }
}

/**
 * The About sheet: app icon, name, version, a short text, the app's appearance (automatic, light or
 * dark; for apps with both looks, see [LocalLilloThemeMode]), the app's language (Android 13+,
 * when it ships in more than one of [languages]), and links to rate it on Google Play (left out while the
 * app isn't published: [playStoreUrl] null) and to the privacy policy. It opens expanded and scrolls
 * ([LilloSheet]); on a short screen the icon sits beside the name to save height.
 */
@Composable
fun LilloAboutSheet(
    icon: Painter,
    iconBackground: Color,
    containerColor: Color,
    texts: AboutTexts,
    privacyUrl: String,
    playStoreUrl: String?,
    onDismiss: () -> Unit,
    modifier: Modifier = Modifier,
    languages: List<Pair<String, String>> = LilloLanguages,
    /** Shown under the text: what only this app offers, such as [LilloWidgetCard]. */
    extra: (@Composable () -> Unit)? = null
) {
    val uriHandler = LocalUriHandler.current
    var pickLanguage by rememberSaveable { mutableStateOf(false) }
    LilloSheet(
        onDismiss = onDismiss,
        containerColor = containerColor,
        modifier = modifier.testTag("about_sheet"),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        AboutIdentity(icon, iconBackground, texts, short = isShortScreen())
        Text(texts.body, textAlign = TextAlign.Center)
        extra?.invoke()
        LocalLilloThemeMode.current?.let { mode -> ThemeModeRow(mode.value) { mode.value = it } }
        if (canPickAppLanguage && languages.size > 1) {
            OutlinedButton(onClick = {
                pickLanguage = true
            }, modifier = Modifier.fillMaxWidth().testTag("language")) {
                Text(stringResource(R.string.lillo_language) + ": " + currentAppLanguageName())
            }
        }
        if (playStoreUrl != null) {
            OutlinedButton(onClick = {
                uriHandler.openUri(playStoreUrl)
            }, modifier = Modifier.fillMaxWidth().testTag("rate")) {
                Text(stringResource(R.string.lillo_about_rate))
            }
        }
        OutlinedButton(onClick = {
            uriHandler.openUri(privacyUrl)
        }, modifier = Modifier.fillMaxWidth().testTag("privacy")) {
            Text(stringResource(R.string.lillo_about_privacy))
        }
    }
    if (pickLanguage && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
        LilloLanguageDialog(onDismiss = { pickLanguage = false }, languages = languages)
    }
}

/** Icon, name and version: stacked, or in one row when [short]. */
@Composable
private fun AboutIdentity(icon: Painter, iconBackground: Color, texts: AboutTexts, short: Boolean) {
    val image = @Composable { size: Int ->
        Image(
            painter = icon,
            contentDescription = null,
            modifier = Modifier.size(size.dp).clip(MaterialTheme.shapes.large).background(iconBackground)
        )
    }
    val version = @Composable {
        Text(
            stringResource(R.string.lillo_about_version, texts.versionName),
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant
        )
    }
    if (short) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(16.dp)) {
            image(56)
            Column {
                Text(texts.title, style = MaterialTheme.typography.titleLarge)
                version()
            }
        }
    } else {
        image(88)
        Text(texts.title, style = MaterialTheme.typography.titleLarge, textAlign = TextAlign.Center)
        version()
    }
}

/**
 * The appearance choice (automatic, light or dark) for an app with its own settings sheet instead
 * of [LilloAboutSheet], which already has it. Nothing for an app with a single look.
 */
@Composable
fun LilloThemeModeChoice(modifier: Modifier = Modifier) {
    val mode = LocalLilloThemeMode.current ?: return
    Box(modifier) { ThemeModeRow(mode.value) { mode.value = it } }
}

/** The appearance choice of [LilloAboutSheet]: automatic, light or dark. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun ThemeModeRow(selected: LilloThemeMode, onSelect: (LilloThemeMode) -> Unit) {
    val labels = mapOf(
        LilloThemeMode.System to R.string.lillo_theme_system,
        LilloThemeMode.Light to R.string.lillo_theme_light,
        LilloThemeMode.Dark to R.string.lillo_theme_dark
    )
    Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(6.dp)) {
        Text(
            stringResource(R.string.lillo_theme),
            style = MaterialTheme.typography.labelLarge,
            color = MaterialTheme.colorScheme.onSurfaceVariant
        )
        // At least a touch target tall: a segment never gives its label's height away.
        SingleChoiceSegmentedButtonRow(Modifier.fillMaxWidth().heightIn(min = 48.dp).testTag("theme_mode")) {
            labels.entries.forEachIndexed { index, (mode, label) ->
                SegmentedButton(
                    selected = mode == selected,
                    onClick = { onSelect(mode) },
                    shape = SegmentedButtonDefaults.itemShape(index, labels.size),
                    modifier = Modifier.testTag("theme_${mode.name.lowercase()}")
                ) { Text(stringResource(label), maxLines = 1, overflow = TextOverflow.Ellipsis) }
            }
        }
    }
}
