package com.jorgelillo.whoslying.ui.screens

import android.os.Build
import androidx.annotation.DrawableRes
import androidx.annotation.StringRes
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Share
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.painter.Painter
import androidx.compose.ui.graphics.vector.rememberVectorPainter
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.jorgelillo.core.designsystem.LilloBigButton
import com.jorgelillo.core.designsystem.LilloIllustration
import com.jorgelillo.core.designsystem.LilloLanguageDialog
import com.jorgelillo.core.designsystem.LilloSettingRow
import com.jorgelillo.core.designsystem.LilloSheet
import com.jorgelillo.core.designsystem.LilloThemeModeChoice
import com.jorgelillo.core.designsystem.R as CoreR
import com.jorgelillo.core.designsystem.canPickAppLanguage
import com.jorgelillo.core.designsystem.currentAppLanguageName
import com.jorgelillo.core.designsystem.rememberLinkOpener
import com.jorgelillo.core.platform.LilloLinks
import com.jorgelillo.core.platform.shareText
import com.jorgelillo.whoslying.BuildConfig
import com.jorgelillo.whoslying.R
import com.jorgelillo.whoslying.ui.WordReport
import com.jorgelillo.whoslying.ui.theme.Neon

val PRIVACY_POLICY_URL = LilloLinks.privacyPolicy("whos-lying")
val PLAY_STORE_URL = LilloLinks.playStore(BuildConfig.APPLICATION_ID)

@Composable
internal fun HowToSheet(onDismiss: () -> Unit) {
    LilloSheet(onDismiss, Neon.Card, verticalArrangement = Arrangement.spacedBy(16.dp)) {
        listOf(
            Triple(R.drawable.role_secret, R.string.how_1_title, R.string.how_1),
            Triple(R.drawable.art_debate, R.string.how_2_title, R.string.how_2),
            Triple(R.drawable.art_vote, R.string.how_3_title, R.string.how_3),
            Triple(R.drawable.art_podium, R.string.how_4_title, R.string.how_4)
        ).forEach { (art, title, body) -> IllustratedCard(art, title, body) }
    }
}

/** Detailed guide to each game mode and the options that change a game. */
@Composable
internal fun ModesSheet(onDismiss: () -> Unit) {
    LilloSheet(
        onDismiss,
        Neon.Card,
        modifier = DialogTags.testTag("modes_sheet"),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        Text(
            stringResource(R.string.modes_title),
            style = MaterialTheme.typography.headlineSmall,
            fontWeight = FontWeight.Black
        )
        Text(stringResource(R.string.modes_intro), color = Neon.Muted)
        listOf(
            ModeGuide(
                R.drawable.mode_original,
                R.string.mode_original,
                R.string.modes_original_who,
                R.string.modes_original_win,
                R.string.modes_original_tip
            ),
            ModeGuide(
                R.drawable.mode_mysterious,
                R.string.mode_mysterious,
                R.string.modes_mysterious_who,
                R.string.modes_mysterious_win,
                R.string.modes_mysterious_tip
            ),
            ModeGuide(
                R.drawable.mode_chaos,
                R.string.mode_chaos,
                R.string.modes_chaos_who,
                R.string.modes_chaos_win,
                R.string.modes_chaos_tip
            )
        ).forEach { mode ->
            Column(Modifier.fillMaxWidth().clip(MaterialTheme.shapes.large).background(Neon.Night).padding(18.dp)) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    LilloIllustration(mode.art, 44.dp)
                    Spacer(Modifier.width(10.dp))
                    Text(
                        stringResource(mode.title),
                        color = Neon.AmberText,
                        style = MaterialTheme.typography.titleLarge,
                        fontWeight = FontWeight.Bold
                    )
                }
                listOf(
                    R.string.modes_who_gets to mode.who,
                    R.string.modes_how_win to mode.win,
                    R.string.modes_tip to mode.tip
                ).forEach { (label, body) ->
                    Text(
                        stringResource(label),
                        color = Neon.TurquoiseText,
                        style = MaterialTheme.typography.labelLarge,
                        modifier = Modifier.padding(top = 12.dp)
                    )
                    Text(stringResource(body), modifier = Modifier.padding(top = 2.dp))
                }
            }
        }
        listOf(
            Triple(R.drawable.art_drawing, R.string.modes_drawing_title, R.string.modes_drawing),
            Triple(R.drawable.art_podium, R.string.modes_scores_title, R.string.modes_scores),
            Triple(R.drawable.art_hint, R.string.modes_hint_title, R.string.modes_hint),
            Triple(R.drawable.role_impostor, R.string.modes_last_guess_title, R.string.modes_last_guess),
            Triple(R.drawable.art_timeup, R.string.modes_timer_title, R.string.modes_timer)
        ).forEach { (art, title, body) -> IllustratedCard(art, title, body) }
    }
}

/** A rules card: its illustration beside the title, the explanation below. */
@Composable
private fun IllustratedCard(@DrawableRes art: Int, @StringRes title: Int, @StringRes body: Int) {
    Column(Modifier.fillMaxWidth().clip(MaterialTheme.shapes.large).background(Neon.Night).padding(18.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            LilloIllustration(art, 44.dp)
            Spacer(Modifier.width(10.dp))
            Text(
                stringResource(title),
                color = Neon.AmberText,
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold
            )
        }
        Text(stringResource(body), modifier = Modifier.padding(top = 6.dp))
    }
}

private class ModeGuide(
    @param:DrawableRes val art: Int,
    @param:StringRes val title: Int,
    @param:StringRes val who: Int,
    @param:StringRes val win: Int,
    @param:StringRes val tip: Int
)

/** Lets the player say what's wrong with a word, then opens the prefilled report form. */
@Composable
internal fun ReportSheet(word: String, decoy: String?, pack: String, language: String, onDismiss: () -> Unit) {
    val openLink = rememberLinkOpener()
    val reasons = listOf(
        R.string.report_offensive,
        R.string.report_typo,
        R.string.report_not_similar,
        R.string.report_difficulty,
        R.string.report_other
    )
        .map { stringResource(it) }
    var chosen by rememberSaveable { mutableStateOf(listOf<String>()) }
    var comment by rememberSaveable { mutableStateOf("") }
    LilloSheet(
        onDismiss,
        Neon.Card,
        modifier = DialogTags.testTag("report_sheet"),
        verticalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        Text(
            stringResource(R.string.report_title),
            style = MaterialTheme.typography.headlineSmall,
            fontWeight = FontWeight.Black
        )
        Text(stringResource(R.string.report_word, word), color = Neon.AmberText, fontWeight = FontWeight.Bold)
        if (decoy !=
            null
        ) {
            Text(stringResource(R.string.report_decoy, decoy), color = Neon.AmberText, fontWeight = FontWeight.Bold)
        }
        Text(stringResource(R.string.report_pick), color = Neon.Muted, style = MaterialTheme.typography.bodySmall)
        reasons.forEachIndexed { i, reason ->
            val selected = reason in chosen
            Row(
                Modifier
                    .fillMaxWidth()
                    .clip(MaterialTheme.shapes.large)
                    .background(Neon.Night)
                    .clickable { chosen = if (selected) chosen - reason else chosen + reason }
                    .padding(horizontal = 16.dp, vertical = 14.dp)
                    .testTag("reason_$i"),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(reason, Modifier.weight(1f), fontWeight = FontWeight.SemiBold)
                Tick(selected)
            }
        }
        OutlinedTextField(
            value = comment,
            onValueChange = { comment = it },
            placeholder = { Text(stringResource(R.string.report_comment)) },
            modifier = Modifier.fillMaxWidth().testTag("report_comment")
        )
        Text(
            stringResource(R.string.report_privacy),
            color = Neon.Muted,
            style = MaterialTheme.typography.bodySmall
        )
        LilloBigButton(stringResource(R.string.report_send), {
            openLink(WordReport.url(word, decoy, pack, language, chosen, comment).toString())
            onDismiss()
        }, modifier = Modifier.testTag("report_send"), enabled = chosen.isNotEmpty() || comment.isNotBlank())
    }
}

/** Settings and about: language, rules, sharing, rating and privacy. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun SettingsSheet(
    onHowTo: () -> Unit,
    onModes: () -> Unit,
    onStats: () -> Unit,
    onWelcome: () -> Unit,
    onDismiss: () -> Unit
) {
    val context = LocalContext.current
    val openLink = rememberLinkOpener()
    var pickLanguage by rememberSaveable { mutableStateOf(false) }
    val shareText = stringResource(R.string.share_text, PLAY_STORE_URL)
    LilloSheet(
        onDismiss = onDismiss,
        containerColor = Neon.Card,
        modifier = Modifier.testTag("settings_sheet"),
        verticalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        Text(
            stringResource(R.string.settings_title),
            style = MaterialTheme.typography.headlineSmall,
            fontWeight = FontWeight.Black
        )
        if (canPickAppLanguage) {
            SettingsRow(
                RowIcon.Of(painterResource(R.drawable.ic_language)),
                stringResource(CoreR.string.lillo_language),
                currentAppLanguageName(),
                "language"
            ) {
                pickLanguage =
                    true
            }
        }
        LilloThemeModeChoice(Modifier.padding(vertical = 4.dp))
        SettingsRow(RowIcon.Art(R.drawable.art_rules), stringResource(R.string.how_to_play), null, "settings_how_to") {
            onDismiss()
            onHowTo()
        }
        SettingsRow(
            RowIcon.Art(R.drawable.mode_mysterious),
            stringResource(R.string.modes_title),
            null,
            "settings_modes"
        ) {
            onDismiss()
            onModes()
        }
        SettingsRow(RowIcon.Art(R.drawable.art_podium), stringResource(R.string.stats_title), null, "settings_stats") {
            onDismiss()
            onStats()
        }
        SettingsRow(
            RowIcon.Of(rememberVectorPainter(Icons.Filled.Share)),
            stringResource(R.string.settings_share),
            stringResource(R.string.settings_share_desc),
            "share"
        ) {
            context.shareText(shareText)
        }
        SettingsRow(
            RowIcon.Art(R.drawable.art_home),
            stringResource(R.string.welcome_settings),
            null,
            "settings_welcome"
        ) {
            onDismiss()
            onWelcome()
        }
        SettingsRow(
            RowIcon.Of(rememberVectorPainter(Icons.Filled.Star)),
            stringResource(CoreR.string.lillo_about_rate),
            null,
            "rate"
        ) {
            openLink(PLAY_STORE_URL)
        }
        SettingsRow(
            RowIcon.Of(rememberVectorPainter(Icons.Filled.Lock)),
            stringResource(CoreR.string.lillo_about_privacy),
            null,
            "privacy"
        ) {
            openLink(PRIVACY_POLICY_URL)
        }
        Text(
            stringResource(R.string.about_body) + "\n" +
                stringResource(CoreR.string.lillo_about_version, BuildConfig.VERSION_NAME),
            style = MaterialTheme.typography.bodySmall,
            color = Neon.Muted,
            textAlign = TextAlign.Center,
            modifier = Modifier.fillMaxWidth().padding(top = 12.dp)
        )
    }
    if (pickLanguage && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
        LilloLanguageDialog(onDismiss = { pickLanguage = false })
    }
}

@Composable
private fun SettingsRow(icon: RowIcon, title: String, subtitle: String?, tag: String, onClick: () -> Unit) =
    LilloSettingRow(
        title,
        // Darker than the sheet's surfaceContainer, so the rows stand out on it.
        containerColor = Neon.Night,
        subtitle = subtitle,
        leadingContent = {
            when (icon) {
                is RowIcon.Art -> LilloIllustration(icon.id, 40.dp)

                is RowIcon.Of -> Box(
                    Modifier.size(40.dp).clip(CircleShape).background(Brush.linearGradient(Neon.Hero)),
                    contentAlignment = Alignment.Center
                ) { Icon(icon.painter, contentDescription = null, tint = Color.White, modifier = Modifier.size(22.dp)) }
            }
        },
        tag = tag,
        contentPadding = PaddingValues(horizontal = 16.dp, vertical = 14.dp),
        onClick = onClick
    ) { Text("›", style = MaterialTheme.typography.headlineSmall, color = Neon.Muted) }

/** What leads a settings row: one of the app's illustrations, or a plain icon on a brand disc. */
private sealed interface RowIcon {
    class Art(@param:DrawableRes val id: Int) : RowIcon
    class Of(val painter: Painter) : RowIcon
}

/** A report reason's state: a turquoise tick when chosen, an empty ring when not. */
@Composable
private fun Tick(selected: Boolean) {
    if (selected) {
        Icon(
            Icons.Filled.CheckCircle,
            contentDescription = null,
            tint = Neon.TurquoiseText,
            modifier = Modifier.size(26.dp)
        )
    } else {
        Box(Modifier.size(26.dp).padding(2.dp).border(2.dp, Neon.Muted, CircleShape))
    }
}
