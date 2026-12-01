package com.jorgelillo.tournaments.ui.home

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Info
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.jorgelillo.core.designsystem.AboutTexts
import com.jorgelillo.core.designsystem.HeroChip
import com.jorgelillo.core.designsystem.LilloAboutSheet
import com.jorgelillo.core.designsystem.LilloBigButton
import com.jorgelillo.core.designsystem.LilloIllustration
import com.jorgelillo.core.designsystem.LilloPage
import com.jorgelillo.core.designsystem.LilloSummaryHero
import com.jorgelillo.core.designsystem.TestTagsAsResourceIds
import com.jorgelillo.core.designsystem.accentEdge
import com.jorgelillo.core.designsystem.idleFloat
import com.jorgelillo.core.designsystem.isShortScreen
import com.jorgelillo.core.platform.LilloLinks
import com.jorgelillo.tournaments.BuildConfig
import com.jorgelillo.tournaments.R
import com.jorgelillo.tournaments.domain.Format
import com.jorgelillo.tournaments.domain.Library
import com.jorgelillo.tournaments.domain.Tournament
import com.jorgelillo.tournaments.domain.Tournaments
import com.jorgelillo.tournaments.ui.formatDay
import com.jorgelillo.tournaments.ui.theme.Arena
import com.jorgelillo.tournaments.ui.theme.ArenaNight

@Composable
internal fun HomeScreen(
    library: Library,
    onOpen: (Tournament) -> Unit,
    onNew: () -> Unit,
    onImport: () -> Unit,
    onStats: () -> Unit,
    onAbout: () -> Unit
) {
    val short = isShortScreen()
    LilloPage(
        title = stringResource(R.string.app_name),
        onBack = null,
        actions = {
            TextButton(onClick = onImport, modifier = Modifier.testTag("import")) {
                Text(stringResource(R.string.action_import))
            }
            if (library.tournaments.isNotEmpty()) {
                IconButton(onClick = onStats, modifier = Modifier.testTag("stats")) {
                    Icon(Icons.Filled.Star, contentDescription = stringResource(R.string.stats_title))
                }
            }
            IconButton(onClick = onAbout, modifier = Modifier.testTag("about")) {
                Icon(Icons.Filled.Info, contentDescription = stringResource(R.string.action_about))
            }
        },
        bottom = {
            if (!short) {
                LilloBigButton(
                    stringResource(R.string.new_tournament),
                    onNew,
                    modifier = Modifier.testTag("new")
                )
            }
        },
        readable = true
    ) {
        if (library.tournaments.isEmpty()) {
            Summary(library)
            if (short) {
                Spacer(Modifier.weight(1f))
            } else {
                // An empty podium waiting for the first champion.
                Box(Modifier.weight(1f).fillMaxWidth(), contentAlignment = Alignment.Center) {
                    LilloIllustration(R.drawable.art_podium, 220.dp, Modifier.idleFloat())
                }
            }
            if (short) {
                LilloBigButton(
                    stringResource(R.string.new_tournament),
                    onNew,
                    modifier = Modifier.testTag("new")
                )
            }
            return@LilloPage
        }
        LazyColumn(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            item { Summary(library) }
            if (short) {
                item {
                    LilloBigButton(stringResource(R.string.new_tournament), onNew, modifier = Modifier.testTag("new"))
                }
            }
            items(library.sorted, key = { it.id }) { TournamentCard(it, onClick = { onOpen(it) }) }
            item { Spacer(Modifier.height(4.dp)) }
        }
    }
}

/** The library at a glance: how many are running and finished, what to play next, the last champion. */
@Composable
private fun Summary(library: Library) {
    val running = library.sorted.filter { it.champion == null }
    val finished = library.sorted.filter { it.champion != null }
    val chips = buildList {
        if (library.tournaments.isEmpty()) add(HeroChip(stringResource(R.string.hero_first), "hero_first"))
        running.firstOrNull()?.let { next ->
            val pending = Tournaments.pending(next).size
            val text = if (pending > 0) {
                pluralStringResource(R.plurals.hero_next_pending, pending, next.name, pending)
            } else {
                stringResource(R.string.hero_next_round, next.name)
            }
            add(HeroChip(text, "hero_next"))
        }
        finished.firstOrNull()?.let { it.player(it.champion) }?.let {
            add(HeroChip(stringResource(R.string.hero_last_champion, it.name), "hero_champion"))
        }
    }
    LilloSummaryHero(
        title = stringResource(R.string.hero_title),
        subtitle = if (library.tournaments.isEmpty()) {
            stringResource(R.string.hero_none)
        } else {
            listOf(
                pluralStringResource(R.plurals.hero_running, running.size, running.size),
                pluralStringResource(R.plurals.hero_finished, finished.size, finished.size)
            ).joinToString(" · ")
        },
        colors = Arena.Hero,
        // Swords while something is being played, the trophy once everything is decided.
        emoji = if (running.isNotEmpty()) "⚔️" else "🏆",
        chips = chips,
        illustration = { size ->
            LilloIllustration(if (running.isNotEmpty()) R.drawable.art_swords else R.drawable.art_trophy, size)
        }
    )
}

@Composable
private fun TournamentCard(t: Tournament, onClick: () -> Unit) {
    val champion = t.player(t.champion)
    Row(
        Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(16.dp))
            .background(Arena.Raised)
            .accentEdge(if (champion != null) Arena.Gold else Arena.Accent)
            .clickable(onClick = onClick)
            .padding(16.dp)
            .testTag("tournament_${t.id}"),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Box(
            Modifier.size(44.dp).background(Arena.High, RoundedCornerShape(12.dp)),
            contentAlignment = Alignment.Center
        ) {
            LilloIllustration(
                when {
                    champion != null -> R.drawable.art_trophy
                    t.format == Format.SWISS -> R.drawable.art_knight
                    else -> R.drawable.art_swords
                },
                32.dp
            )
        }
        Spacer(Modifier.width(14.dp))
        Column(Modifier.weight(1f)) {
            Text(t.name, fontWeight = FontWeight.Bold, fontSize = 17.sp, maxLines = 1, overflow = TextOverflow.Ellipsis)
            Text(
                listOf(
                    t.game,
                    formatDay(t.epochDay),
                    pluralStringResource(R.plurals.players_count, t.players.size, t.players.size)
                )
                    .filter { it.isNotBlank() }.joinToString(" · "),
                color = Arena.Muted,
                fontSize = 13.sp,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
            val pending = Tournaments.pending(t).size
            Text(
                when {
                    champion != null -> stringResource(R.string.status_champion, champion.name)
                    pending > 0 -> pluralStringResource(R.plurals.status_pending, pending, pending)
                    else -> stringResource(R.string.status_next_round)
                },
                color = if (champion != null) Arena.GoldText else Arena.AccentText,
                fontSize = 13.sp,
                fontWeight = FontWeight.SemiBold
            )
        }
    }
}

/** Paste a link (or a whole chat message with one) from another phone. */
@Composable
internal fun ImportDialog(onImport: (String) -> Unit, onDismiss: () -> Unit) {
    var text by rememberSaveable { mutableStateOf("") }
    AlertDialog(
        onDismissRequest = onDismiss,
        modifier = TestTagsAsResourceIds,
        title = { Text(stringResource(R.string.import_title)) },
        text = {
            Column {
                Text(stringResource(R.string.import_body), color = Arena.Muted)
                Spacer(Modifier.height(12.dp))
                OutlinedTextField(
                    value = text,
                    onValueChange = { text = it },
                    placeholder = { Text("https://jorgelillo7.github.io/t/#…") },
                    maxLines = 4,
                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                    modifier = Modifier.fillMaxWidth().testTag("import_text")
                )
            }
        },
        confirmButton = {
            TextButton(onClick = {
                onImport(text)
            }, enabled = text.isNotBlank(), modifier = Modifier.testTag("import_ok")) {
                Text(stringResource(R.string.action_import))
            }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.action_cancel)) } }
    )
}

@Composable
internal fun AboutSheet(onDismiss: () -> Unit) = LilloAboutSheet(
    icon = painterResource(R.drawable.ic_launcher_foreground),
    iconBackground = ArenaNight.IconBackground,
    containerColor = Arena.Raised,
    texts = AboutTexts(
        title = stringResource(R.string.app_name),
        version = stringResource(R.string.about_version, BuildConfig.VERSION_NAME),
        body = stringResource(R.string.about_body),
        rate = stringResource(R.string.about_rate),
        privacy = stringResource(R.string.about_open_privacy)
    ),
    privacyUrl = LilloLinks.privacyPolicy("tournaments"),
    playStoreUrl = LilloLinks.playStore("com.jorgelillo.tournaments"),
    onDismiss = onDismiss
)
