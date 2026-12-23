package com.jorgelillo.whoslying.ui.screens

import android.content.res.Resources
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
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
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.jorgelillo.core.designsystem.ConfettiRain
import com.jorgelillo.core.designsystem.LilloBigButton
import com.jorgelillo.core.designsystem.LilloIllustration
import com.jorgelillo.core.designsystem.LilloPage
import com.jorgelillo.core.designsystem.entrance
import com.jorgelillo.core.designsystem.isShortScreen
import com.jorgelillo.whoslying.R
import com.jorgelillo.whoslying.domain.Match
import com.jorgelillo.whoslying.ui.theme.Neon
import com.jorgelillo.whoslying.ui.theme.NightStage

/** Players by points, best first. */
private fun ranking(players: List<String>, scores: Map<String, Int>) =
    (players + scores.keys).distinct().sortedByDescending {
        scores[it]
            ?: 0
    }

@Composable
private fun RankRow(player: String, players: List<String>, points: Int, gained: Int?) {
    Row(
        Modifier
            .fillMaxWidth()
            .clip(MaterialTheme.shapes.extraLarge)
            .background(Color.Black.copy(alpha = 0.25f))
            .padding(horizontal = 16.dp, vertical = 12.dp)
            .testTag("rank_$player"),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Avatar(player, players, 40.dp)
        Text(
            player,
            Modifier.weight(1f).padding(horizontal = 14.dp),
            color = Color.White,
            style = MaterialTheme.typography.titleMedium,
            fontWeight = FontWeight.SemiBold,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis
        )
        if (gained != null) {
            Text(
                "+$gained",
                color = Neon.OnFill,
                fontWeight = FontWeight.Black,
                modifier = Modifier.padding(
                    end = 12.dp
                ).clip(CircleShape).background(Neon.Go).padding(horizontal = 12.dp, vertical = 4.dp)
            )
        }
        Text("$points", color = Color.White, fontSize = 24.sp, fontWeight = FontWeight.Black)
    }
}

/** Between rounds: the running ranking with what the last game gave, then the next round. */
@Composable
internal fun RankingScreen(
    players: List<String>,
    scores: Map<String, Int>,
    lastPoints: Map<String, Int>,
    /** Rounds left in the match; null when there is no limit. */
    roundsLeft: Int?,
    roundsPlayed: Int,
    onNextRound: () -> Unit,
    onReset: () -> Unit,
    onBack: () -> Unit
) {
    NightStage {
        var confirmReset by rememberSaveable { mutableStateOf(false) }
        LilloPage(
            title = null,
            onBack = onBack,
            sideActionsWhenShort = true,
            background = Neon.RevealBackdrop,
            bottom = {
                LilloBigButton(
                    stringResource(R.string.continue_),
                    onNextRound,
                    modifier = Modifier.testTag("next_round"),
                    color = Neon.Go,
                    contentColor = Neon.OnFill
                )
                TextButton(
                    onClick = {
                        if (confirmReset) {
                            onReset()
                            confirmReset = false
                        } else {
                            confirmReset = true
                        }
                    },
                    modifier = Modifier.align(Alignment.CenterHorizontally).testTag("reset_scores")
                ) {
                    Text(
                        stringResource(if (confirmReset) R.string.scores_reset_confirm else R.string.scores_reset),
                        color = Color.White.copy(alpha = 0.75f)
                    )
                }
            },
            readable = true
        ) {
            Column(
                Modifier.weight(1f).fillMaxWidth().verticalScroll(rememberScrollState()),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                LilloIllustration(R.drawable.art_podium, 96.dp)
                Text(
                    stringResource(R.string.scores_title),
                    color = Color.White,
                    style = MaterialTheme.typography.headlineMedium,
                    fontWeight = FontWeight.Black
                )
                Text(
                    if (roundsLeft != null) {
                        pluralStringResource(R.plurals.scores_rounds_left, roundsLeft, roundsLeft)
                    } else {
                        stringResource(R.string.scores_rounds_free, roundsPlayed)
                    },
                    color = Color.White.copy(alpha = 0.9f),
                    style = MaterialTheme.typography.titleMedium,
                    modifier = Modifier.padding(bottom = 16.dp).testTag("rounds_left")
                )
                ranking(players, scores).forEach { player ->
                    RankRow(player, players, scores[player] ?: 0, lastPoints[player])
                    Spacer(Modifier.height(10.dp))
                }
                Text(
                    stringResource(R.string.scores_rules),
                    color = Color.White.copy(alpha = 0.85f),
                    style = MaterialTheme.typography.bodySmall,
                    textAlign = TextAlign.Center
                )
            }
        }
    }
}

/** End of a match: the winner big in the middle with fireworks, everyone else below. */
@Composable
internal fun PodiumScreen(
    players: List<String>,
    scores: Map<String, Int>,
    onNewMatch: () -> Unit,
    onShare: () -> Unit,
    onStats: () -> Unit,
    onHome: () -> Unit
) {
    NightStage {
        val leaders = Match.leaders(scores)
        Box(Modifier.fillMaxSize()) {
            LilloPage(
                title = null,
                onBack = null,
                sideActionsWhenShort = true,
                background = Neon.RevealBackdrop,
                bottom = {
                    LilloBigButton(
                        stringResource(R.string.podium_new_match),
                        onNewMatch,
                        modifier = Modifier.testTag("new_match"),
                        color = Neon.Go,
                        contentColor = Neon.OnFill
                    )
                    FlowRow(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.Center) {
                        val actions = listOfNotNull(
                            Triple(R.string.result_share, "share_podium", onShare).takeIf { leaders.isNotEmpty() },
                            Triple(R.string.stats_open, "open_stats", onStats),
                            Triple(R.string.home, "home", onHome)
                        )
                        actions.forEach { (label, tag, onClick) ->
                            TextButton(onClick = onClick, modifier = Modifier.testTag(tag)) {
                                Text(stringResource(label), color = Color.White.copy(alpha = 0.85f))
                            }
                        }
                    }
                },
                readable = true
            ) {
                val short = isShortScreen()
                val winnerBlock = @Composable {
                    LilloIllustration(R.drawable.art_podium, if (short) 64.dp else 140.dp, Modifier.entrance())
                    if (leaders.size == 1) {
                        val winner = leaders.single()
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            modifier = Modifier.padding(top = if (short) 4.dp else 12.dp)
                        ) {
                            Avatar(winner, players, if (short) 72.dp else 128.dp, ring = Color.White, champion = true)
                        }
                        Text(
                            winner,
                            color = Color.White,
                            fontSize = if (short) 28.sp else 34.sp,
                            fontWeight = FontWeight.Black,
                            modifier = Modifier.padding(top = if (short) 4.dp else 12.dp).testTag("podium_title")
                        )
                        Text(
                            "${scores[winner] ?: 0}",
                            color = Neon.AmberText,
                            fontSize = if (short) 36.sp else 56.sp,
                            fontWeight = FontWeight.Black
                        )
                    } else {
                        Text(
                            if (leaders.isEmpty()) {
                                stringResource(
                                    R.string.podium_nobody
                                )
                            } else {
                                stringResource(R.string.podium_tie, leaders.joinToString(" · "))
                            },
                            color = Color.White,
                            fontSize = if (short) 26.sp else 32.sp,
                            lineHeight = if (short) 32.sp else 38.sp,
                            fontWeight = FontWeight.Black,
                            textAlign = TextAlign.Center,
                            modifier = Modifier.padding(vertical = if (short) 8.dp else 16.dp).testTag("podium_title")
                        )
                    }
                }
                val others = @Composable {
                    ranking(players, scores).filterNot {
                        leaders.size == 1 && it == leaders.single()
                    }.forEach { player ->
                        RankRow(player, players, scores[player] ?: 0, gained = null)
                        Spacer(Modifier.height(10.dp))
                    }
                }
                // Above the two layouts, so folding or turning keeps them.
                val scroll = rememberScrollState()
                val othersScroll = rememberScrollState()
                if (short) {
                    // Landscape and handhelds: the winner beside the rest, or the ranking falls below the fold.
                    Row(
                        Modifier.weight(1f).fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(24.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column(
                            Modifier.weight(0.7f).verticalScroll(scroll),
                            horizontalAlignment = Alignment.CenterHorizontally
                        ) {
                            winnerBlock()
                        }
                        Column(Modifier.weight(1f).verticalScroll(othersScroll)) { others() }
                    }
                } else {
                    Column(
                        Modifier.weight(1f).fillMaxWidth().verticalScroll(scroll),
                        horizontalAlignment = Alignment.CenterHorizontally
                    ) {
                        winnerBlock()
                        Spacer(Modifier.height(20.dp))
                        others()
                    }
                }
            }
            if (leaders.isNotEmpty()) ConfettiRain(Neon.Confetti, Modifier.fillMaxSize())
        }
    }
}

/** The podium as a chat message: who won, everyone's points and where to get the app. */
internal fun podiumText(resources: Resources, players: List<String>, scores: Map<String, Int>): String {
    val leaders = Match.leaders(scores)
    val title = if (leaders.size == 1) {
        resources.getString(R.string.podium_share, leaders.single())
    } else {
        resources.getString(R.string.podium_share_tie, leaders.joinToString(" · "))
    }
    val points = ranking(players, scores).joinToString(" · ") { "$it ${scores[it] ?: 0}" }
    return "$title\n$points\n$PLAY_STORE_URL"
}
