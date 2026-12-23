package com.jorgelillo.tournaments.ui.tournament

import android.content.Context
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyListState
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.MoreVert
import androidx.compose.material.icons.filled.Share
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.PrimaryTabRow
import androidx.compose.material3.Tab
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.platform.LocalResources
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.jorgelillo.core.designsystem.ConfettiBurst
import com.jorgelillo.core.designsystem.LilloBigButton
import com.jorgelillo.core.designsystem.LilloIllustration
import com.jorgelillo.core.designsystem.LilloPage
import com.jorgelillo.core.designsystem.LilloSecondaryButton
import com.jorgelillo.core.designsystem.R as CoreR
import com.jorgelillo.core.designsystem.TestTagsAsResourceIds
import com.jorgelillo.core.designsystem.isShortScreen
import com.jorgelillo.core.designsystem.isWideScreen
import com.jorgelillo.tournaments.R
import com.jorgelillo.tournaments.domain.Format
import com.jorgelillo.tournaments.domain.Match
import com.jorgelillo.tournaments.domain.Stage
import com.jorgelillo.tournaments.domain.Tournament
import com.jorgelillo.tournaments.domain.Tournaments
import com.jorgelillo.tournaments.ui.bestOfLabel
import com.jorgelillo.tournaments.ui.championNames
import com.jorgelillo.tournaments.ui.formatDay
import com.jorgelillo.tournaments.ui.setup.Kind
import com.jorgelillo.tournaments.ui.theme.Arena
import kotlin.random.Random
import kotlinx.coroutines.launch

private enum class Tab { MATCHES, BRACKET, STANDINGS }

@Composable
internal fun TournamentScreen(
    t: Tournament,
    onChange: ((Tournament) -> Tournament) -> Unit,
    onDelete: () -> Unit,
    onBack: () -> Unit,
    exportImage: suspend (Context, Tournament) -> Unit = { context, t -> shareImage(context, t) },
    onEditNames: () -> Unit = {},
    /** Another tournament with these players and settings. */
    onAgain: () -> Unit = {}
) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val resources = LocalResources.current
    val tabs = buildList {
        add(Tab.MATCHES)
        if (t.format == Format.SWISS) add(Tab.STANDINGS)
        if (t.eliminationRounds > 0) add(Tab.BRACKET)
    }
    var tab by rememberSaveable { mutableStateOf(if (t.format == Format.ELIMINATION) Tab.BRACKET else Tab.MATCHES) }
    if (tab !in tabs) tab = Tab.MATCHES
    var editing by rememberSaveable(stateSaver = MatchKey.Saver) { mutableStateOf<MatchKey?>(null) }
    var sharing by rememberSaveable { mutableStateOf(false) }
    var menu by remember { mutableStateOf(false) }
    var confirmDelete by rememberSaveable { mutableStateOf(false) }

    // Two exports at once would rewrite the one shared file while the first share sheet has it open.
    var exporting by remember { mutableStateOf(false) }
    val export: () -> Unit = {
        if (!exporting) {
            exporting = true
            scope.launch {
                try {
                    exportImage(context, t)
                } finally {
                    exporting = false
                }
            }
        }
    }

    // Wide screens show the matches and one other tab side by side; the tab picked on a phone is kept
    // for when the window narrows again.
    val sideTabs = tabs - Tab.MATCHES
    val wide = isWideScreen() && sideTabs.isNotEmpty()
    val matchList = rememberLazyListState(firstPendingItem(t)) // in the tab or in its own pane: the same scroll
    val sideTab = if (tab == Tab.MATCHES) sideTabs.firstOrNull() ?: Tab.MATCHES else tab

    // Confetti only when the champion is decided while watching: not when the screen opens, and not
    // again when it is recreated (rotation), so the champion celebrated is saved.
    val champions = remember(t) { t.champions }
    val decided = if (champions.isEmpty()) NO_CHAMPION else champions.hashCode()
    var celebrated by rememberSaveable(t.id) { mutableIntStateOf(decided) }
    var burst by remember { mutableStateOf<Int?>(null) }
    val haptics = LocalHapticFeedback.current
    LaunchedEffect(decided) {
        if (decided == NO_CHAMPION) {
            celebrated = NO_CHAMPION
            burst = null
        } else if (decided != celebrated) {
            celebrated = decided
            burst = decided
            haptics.performHapticFeedback(HapticFeedbackType.LongPress)
        }
    }

    Box(Modifier.fillMaxSize()) {
        LilloPage(
            readable = false, // the bracket uses all the width it gets
            title = t.name,
            onBack = onBack,
            actions = {
                IconButton(onClick = { sharing = true }, modifier = Modifier.testTag("share")) {
                    Icon(Icons.Filled.Share, contentDescription = stringResource(R.string.action_share))
                }
                Box {
                    IconButton(onClick = { menu = true }, modifier = Modifier.testTag("menu")) {
                        Icon(Icons.Filled.MoreVert, contentDescription = stringResource(R.string.action_more))
                    }
                    DropdownMenu(expanded = menu, onDismissRequest = {
                        menu = false
                    }, modifier = TestTagsAsResourceIds) {
                        DropdownMenuItem(
                            text = { Text(stringResource(R.string.action_edit_names)) },
                            onClick = {
                                menu = false
                                onEditNames()
                            },
                            modifier = Modifier.testTag("edit_names")
                        )
                        if (champions.isNotEmpty()) {
                            DropdownMenuItem(
                                text = { Text(stringResource(R.string.action_again)) },
                                onClick = {
                                    menu = false
                                    onAgain()
                                },
                                modifier = Modifier.testTag("again_menu")
                            )
                        }
                        if (Tournaments.canRedraw(t)) {
                            DropdownMenuItem(
                                text = { Text(stringResource(R.string.action_redraw)) },
                                onClick = {
                                    menu = false
                                    onChange { Tournaments.draw(it, Random.Default) }
                                },
                                modifier = Modifier.testTag("redraw_menu")
                            )
                        }
                        if (Tournaments.canUnpairLastRound(t)) {
                            DropdownMenuItem(
                                text = { Text(stringResource(R.string.action_unpair)) },
                                onClick = {
                                    menu = false
                                    onChange(Tournaments::unpairLastRound)
                                },
                                modifier = Modifier.testTag("unpair_menu")
                            )
                        }
                        DropdownMenuItem(
                            text = { Text(stringResource(R.string.export_image)) },
                            onClick = {
                                menu = false
                                export()
                            },
                            enabled = !exporting,
                            modifier = Modifier.testTag("export_image")
                        )
                        DropdownMenuItem(
                            text = { Text(stringResource(R.string.export_csv)) },
                            onClick = {
                                menu = false
                                shareCsv(context, t)
                            },
                            modifier = Modifier.testTag("export_csv")
                        )
                        DropdownMenuItem(
                            text = { Text(stringResource(R.string.action_delete), color = Arena.CoralText) },
                            onClick = {
                                menu = false
                                confirmDelete = true
                            },
                            modifier = Modifier.testTag("delete")
                        )
                    }
                }
            },
            bottom = { if (!wide) NextStep(t, onChange, onAgain) }
        ) {
            val champion = resources.championNames(t)
            val title = stringResource(if (champions.size > 1) R.string.champions_label else R.string.champion_label)
            // Landscape / handhelds: no room for the banner, the champion goes in the summary line.
            val short = isShortScreen()
            Text(
                listOfNotNull(
                    champion?.takeIf { short }?.let { if (champions.size > 1) "🏆 $title: $it" else "🏆 $it" },
                    t.game,
                    formatDay(t.epochDay),
                    resources.bestOfLabel(t.bestOf),
                    stringResource(Kind.of(t).label)
                ).filter { it.isNotBlank() }.joinToString(" · "),
                color = Arena.Muted,
                fontSize = 13.sp,
                // A shared title takes the lines its names need.
                maxLines = if (champions.size > 1) Int.MAX_VALUE else 1,
                overflow = TextOverflow.Ellipsis
            )
            if (champion != null && !short) ChampionBanner(title, champion, shared = champions.size > 1)
            val onEdit = { m: Match -> editing = MatchKey.of(m) }
            Row(Modifier.weight(1f).fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(24.dp)) {
                if (wide) {
                    // Tablets in landscape: the matches on the left, the bracket or standings beside them.
                    Column(Modifier.width(MATCHES_PANE_WIDTH).fillMaxHeight()) {
                        Tabs(listOf(Tab.MATCHES), Tab.MATCHES) {}
                        Spacer(Modifier.height(8.dp))
                        Box(Modifier.weight(1f).fillMaxWidth()) { MatchList(t, matchList, onEdit) }
                        Column(Modifier.padding(top = 12.dp)) { NextStep(t, onChange, onAgain) }
                    }
                }
                // One place in the code for the tab, beside the matches or alone: folding keeps its zoom,
                // its scroll and an open question.
                Column(Modifier.weight(1f).fillMaxHeight()) {
                    if (wide) {
                        Tabs(sideTabs, sideTab) { tab = it }
                    } else if (tabs.size > 1) {
                        Tabs(tabs, tab) {
                            // Results may have come in from the bracket since the list was last on screen.
                            if (it == Tab.MATCHES && tab != it) matchList.requestScrollToItem(firstPendingItem(t))
                            tab = it
                        }
                    }
                    Spacer(Modifier.height(8.dp))
                    Box(Modifier.weight(1f).fillMaxWidth()) {
                        TabContent(t, if (wide) sideTab else tab, matchList, onEdit, onChange)
                    }
                }
            }
        }
        ConfettiBurst(burst, Arena.Confetti, Modifier.fillMaxSize())
    }

    editing?.let { key ->
        val match = t.matches.firstOrNull { key.matches(it) }
        if (match == null || match.a == null || match.b == null) {
            LaunchedEffect(key) { editing = null }
        } else {
            ResultSheet(
                t = t,
                match = match,
                onSave = { winsA, winsB, draw, comment ->
                    editing = null
                    onChange { Tournaments.record(it, match, winsA, winsB, comment, draw) }
                },
                onClear = {
                    editing = null
                    onChange { Tournaments.clear(it, match) }
                },
                onDismiss = { editing = null }
            )
        }
    }
    if (sharing) ShareSheet(t, exporting, onExportImage = export, onDismiss = { sharing = false })
    if (confirmDelete) {
        AlertDialog(
            onDismissRequest = { confirmDelete = false },
            modifier = TestTagsAsResourceIds,
            title = { Text(stringResource(R.string.delete_title, t.name)) },
            text = { Text(stringResource(R.string.delete_body)) },
            confirmButton = {
                TextButton(onClick = {
                    confirmDelete = false
                    onDelete()
                }, modifier = Modifier.testTag("delete_ok")) {
                    Text(stringResource(R.string.action_delete), color = Arena.CoralText)
                }
            },
            dismissButton = {
                TextButton(onClick = { confirmDelete = false }) { Text(stringResource(CoreR.string.lillo_cancel)) }
            }
        )
    }
}

private val MATCHES_PANE_WIDTH = 400.dp
private const val NO_CHAMPION = -1

@Composable
private fun Tabs(tabs: List<Tab>, selected: Tab, onSelect: (Tab) -> Unit) {
    PrimaryTabRow(
        selectedTabIndex = tabs.indexOf(selected),
        containerColor = androidx.compose.ui.graphics.Color.Transparent,
        contentColor = Arena.Cream
    ) {
        tabs.forEach { option ->
            Tab(
                selected = option == selected,
                onClick = { onSelect(option) },
                modifier = Modifier.testTag("tab_${option.name.lowercase()}"),
                text = {
                    Text(
                        stringResource(
                            when (option) {
                                Tab.MATCHES -> R.string.tab_matches
                                Tab.BRACKET -> R.string.tab_bracket
                                Tab.STANDINGS -> R.string.tab_standings
                            }
                        )
                    )
                }
            )
        }
    }
}

@Composable
private fun TabContent(
    t: Tournament,
    tab: Tab,
    matchList: LazyListState,
    onEdit: (Match) -> Unit,
    onChange: ((Tournament) -> Tournament) -> Unit
) = when (tab) {
    Tab.MATCHES -> MatchList(t, matchList, onEdit)
    Tab.BRACKET -> BracketView(t, onEdit)
    Tab.STANDINGS -> StandingsView(t, onChange)
}

/**
 * The one thing to do next: the next Swiss round or the top cut as the big button; once it is over,
 * another with the same people (in the menu only where the height is short).
 */
@Composable
private fun NextStep(t: Tournament, onChange: ((Tournament) -> Tournament) -> Unit, onAgain: () -> Unit) {
    val short = isShortScreen()
    when {
        Tournaments.canPairNextRound(t) -> LilloBigButton(
            stringResource(
                R.string.action_pair_round,
                Tournaments.currentSwissRound(t) + 1
            ),
            {
                onChange { Tournaments.pairNextRound(it) }
            },
            modifier = Modifier.testTag("next_round")
        )

        Tournaments.canStartTopCut(t) -> LilloBigButton(stringResource(R.string.action_start_top_cut, t.topCut), {
            onChange(Tournaments::startTopCut)
        }, modifier = Modifier.testTag("top_cut"))

        t.isOver && !short -> LilloSecondaryButton(
            stringResource(R.string.action_again),
            onAgain,
            Modifier.testTag("again")
        )
    }
}

@Composable
private fun ChampionBanner(title: String, names: String, shared: Boolean) {
    Row(
        Modifier
            .padding(top = 10.dp)
            .fillMaxWidth()
            .background(Arena.Gold, RoundedCornerShape(14.dp))
            .padding(horizontal = 16.dp, vertical = 10.dp)
            .testTag("champion"),
        verticalAlignment = Alignment.CenterVertically
    ) {
        LilloIllustration(R.drawable.art_trophy, 40.dp)
        Spacer(Modifier.width(12.dp))
        Column {
            Text(
                title,
                color = Arena.OnGold,
                fontSize = 12.sp,
                fontWeight = FontWeight.Bold
            )
            Text(
                names,
                color = Arena.OnGold,
                fontSize = if (shared) 16.sp else 20.sp,
                fontWeight = FontWeight.Black,
                maxLines = if (shared) Int.MAX_VALUE else 1,
                overflow = TextOverflow.Ellipsis
            )
        }
    }
}

/** A match by position, so the sheet survives the tournament being saved again. */
data class MatchKey(val stage: Stage, val round: Int, val slot: Int) {
    fun matches(m: Match) = m.stage == stage && m.round == round && m.slot == slot

    companion object {
        fun of(m: Match) = MatchKey(m.stage, m.round, m.slot)

        val Saver = androidx.compose.runtime.saveable.Saver<MatchKey?, String>(
            save = { it?.let { k -> "${k.stage.name}:${k.round}:${k.slot}" } ?: "" },
            restore = { raw ->
                raw.split(':').takeIf {
                    it.size == 3
                }?.let { MatchKey(Stage.valueOf(it[0]), it[1].toInt(), it[2].toInt()) }
            }
        )
    }
}
