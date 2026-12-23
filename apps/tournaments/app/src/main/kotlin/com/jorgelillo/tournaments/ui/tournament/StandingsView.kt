package com.jorgelillo.tournaments.ui.tournament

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
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.jorgelillo.core.designsystem.LilloConfirmDialog
import com.jorgelillo.tournaments.R
import com.jorgelillo.tournaments.domain.Standings
import com.jorgelillo.tournaments.domain.Swiss
import com.jorgelillo.tournaments.domain.Tournament
import com.jorgelillo.tournaments.domain.Tournaments
import com.jorgelillo.tournaments.ui.theme.Arena
import kotlin.math.roundToInt

/** From this font scale on, the table keeps the points beside the name and puts the rest under it. */
private const val LARGE_FONT = 1.5f

/**
 * Swiss table: points, W-D-L and the first two tie-breakers; a gold line marks the top cut. The
 * columns grow with the phone's font size. While a round is still to be paired, a tap on a player
 * says they leave, or that they are back.
 */
@Composable
internal fun StandingsView(t: Tournament, onChange: ((Tournament) -> Tournament) -> Unit = {}) {
    var asking by rememberSaveable { mutableStateOf<Int?>(null) }
    val rows = remember(t) { Standings.of(t) }
    val places = remember(t) { Standings.places(t, rows) }
    val cutRow = remember(t) { Swiss.cutRow(t, rows) }
    val large = LocalDensity.current.fontScale >= LARGE_FONT
    LazyColumn(Modifier.testTag("standings"), verticalArrangement = Arrangement.spacedBy(4.dp)) {
        item {
            Row(Modifier.fillMaxWidth().padding(horizontal = 10.dp, vertical = 4.dp)) {
                Header("#", 28)
                Text(
                    stringResource(R.string.standings_player),
                    color = Arena.Muted,
                    fontSize = 12.sp,
                    modifier = Modifier.weight(1f)
                )
                Header(stringResource(R.string.standings_points), 40)
                if (!large) {
                    Header(stringResource(R.string.standings_record), 64)
                    Header("OMW", 44)
                    Header("GW", 44)
                }
            }
        }
        itemsIndexed(rows, key = { _, s -> s.player }) { i, s ->
            if (cutRow >= 0 && i == cutRow + 1) {
                Row(Modifier.fillMaxWidth().padding(vertical = 4.dp), verticalAlignment = Alignment.CenterVertically) {
                    Box(Modifier.weight(1f).height(2.dp).background(Arena.Gold))
                    Text(
                        stringResource(R.string.setup_top_cut_n, t.topCut),
                        color = Arena.GoldText,
                        fontSize = 11.sp,
                        modifier = Modifier.padding(horizontal = 8.dp)
                    )
                    Box(Modifier.weight(1f).height(2.dp).background(Arena.Gold))
                }
            }
            val leader = places[i] == 1 && s.points > 0
            val left = s.player in t.dropped
            val movable = Tournaments.canDrop(t, s.player) || Tournaments.canReturn(t, s.player)
            Row(
                Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(10.dp))
                    .background(Arena.Raised)
                    .then(if (movable) Modifier.clickable { asking = s.player } else Modifier)
                    .padding(horizontal = 10.dp, vertical = 10.dp)
                    .testTag("standing_${s.player}"),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    "${places[i]}",
                    color = if (leader) Arena.GoldText else Arena.Muted,
                    fontWeight = FontWeight.Bold,
                    modifier = Modifier.width(columnWidth(28))
                )
                val record = "${s.wins}-${s.draws}-${s.losses}"
                Column(Modifier.weight(1f)) {
                    Text(
                        t.player(s.player)?.name.orEmpty(),
                        fontWeight = FontWeight.Bold,
                        color = if (leader) {
                            Arena.GoldText
                        } else if (left) {
                            Arena.Muted
                        } else {
                            Arena.Cream
                        },
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis
                    )
                    if (left) Text(stringResource(R.string.standings_left), color = Arena.Muted, fontSize = 12.sp)
                    if (large) {
                        Text(
                            stringResource(
                                R.string.standings_details,
                                record,
                                percent(s.opponentsWinRate),
                                percent(s.gameWinRate)
                            ),
                            color = Arena.Muted,
                            fontSize = 13.sp
                        )
                    }
                }
                Cell("${s.points}", 40, bold = true)
                if (!large) {
                    Cell(record, 64)
                    Cell(percent(s.opponentsWinRate), 44)
                    Cell(percent(s.gameWinRate), 44)
                }
            }
        }
        if (t.players.any { Tournaments.canDrop(t, it.id) }) {
            item {
                Text(
                    stringResource(R.string.standings_leave_hint),
                    color = Arena.Muted,
                    fontSize = 13.sp,
                    modifier = Modifier.padding(horizontal = 10.dp, vertical = 8.dp)
                )
            }
        }
        item { Spacer(Modifier.height(8.dp)) }
    }
    asking?.let { player ->
        val left = player in t.dropped
        LilloConfirmDialog(
            text = stringResource(
                if (left) R.string.return_question else R.string.leave_question,
                t.player(player)?.name.orEmpty()
            ),
            confirmLabel = stringResource(if (left) R.string.return_confirm else R.string.leave_confirm),
            tag = "who_plays",
            onConfirm = {
                asking = null
                onChange { if (left) Tournaments.comeBack(it, player) else Tournaments.drop(it, player) }
            },
            onDismiss = { asking = null }
        )
    }
}

private fun percent(v: Double) = "${(v * 100).roundToInt()}%"

/** [width] dp at the default font size, wider as the text grows. */
@Composable
private fun columnWidth(width: Int): Dp = with(LocalDensity.current) { width.sp.toDp() }

@Composable
private fun Header(text: String, width: Int) = Text(
    text,
    color = Arena.Muted,
    fontSize = 12.sp,
    textAlign = TextAlign.Center,
    modifier = Modifier.width(columnWidth(width))
)

@Composable
private fun Cell(text: String, width: Int, bold: Boolean = false) = Text(
    text,
    fontSize = 13.sp,
    fontWeight = if (bold) FontWeight.Black else FontWeight.Normal,
    textAlign = TextAlign.Center,
    modifier = Modifier.width(columnWidth(width))
)
