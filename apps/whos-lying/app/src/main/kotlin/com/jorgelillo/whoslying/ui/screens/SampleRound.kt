package com.jorgelillo.whoslying.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.Saver
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.jorgelillo.whoslying.R
import com.jorgelillo.whoslying.domain.Game
import com.jorgelillo.whoslying.domain.GuessMatch
import com.jorgelillo.whoslying.ui.theme.Neon
import kotlinx.serialization.json.Json

/** Where the sample round is: the three cards, the vote, the exposure, the result. */
internal enum class SampleStep { REVEAL, VOTE, EXPOSE, RESULT }

private val GameSaver = Saver<Game, String>(
    save = { Json.encodeToString(Game.serializer(), it) },
    restore = { Json.decodeFromString(Game.serializer(), it) }
)

/**
 * A first-time host's practice round on the real round screens: everyone's card, one vote, who it
 * was, who won, then [onDone]. It holds its own game, so nothing reaches the group's saved state,
 * and a badge on every step says it is a sample.
 */
@Composable
internal fun SampleRoundScreen(dealt: Game, onDone: () -> Unit, start: SampleStep = SampleStep.REVEAL) {
    var game by rememberSaveable(stateSaver = GameSaver) { mutableStateOf(dealt) }
    var step by rememberSaveable { mutableStateOf(start) }
    Box(Modifier.fillMaxSize()) {
        when (step) {
            SampleStep.REVEAL -> RevealScreen(game, onDone = { step = SampleStep.VOTE }, onQuit = onDone)

            SampleStep.VOTE -> VotingScreen(
                game = game,
                alive = remember(game) { game.alive.map { it.player }.toSet() },
                forced = false,
                onConfirm = { player ->
                    game = game.eliminate(player)
                    step = SampleStep.EXPOSE
                },
                onBack = onDone
            )

            SampleStep.EXPOSE -> game.lastElimination?.let { out ->
                ExposeScreen(
                    game = game,
                    elimination = out,
                    onGuess = { GuessMatch.WRONG },
                    onSettleGuess = {},
                    onContinue = { step = SampleStep.RESULT },
                    onGameOver = { step = SampleStep.RESULT }
                )
            }

            SampleStep.RESULT -> ResultScreen(
                game = game,
                lastElimination = game.lastElimination,
                drawing = emptyList(),
                onShareDrawing = {},
                roundsLeft = null,
                onSeeWinner = onDone,
                onReport = null,
                onContinue = onDone,
                onHome = onDone
            )
        }
        // Top right: the round screens keep their title and back arrow on the left.
        SampleBadge(Modifier.align(Alignment.TopEnd))
    }
}

@Composable
private fun SampleBadge(modifier: Modifier = Modifier) = Text(
    stringResource(R.string.sample_badge),
    color = Neon.OnFill,
    style = MaterialTheme.typography.labelLarge,
    fontWeight = FontWeight.Bold,
    modifier = modifier
        .statusBarsPadding()
        .padding(top = 14.dp, end = 16.dp)
        .clip(CircleShape)
        .background(Neon.Amber)
        .padding(horizontal = 14.dp, vertical = 6.dp)
        .testTag("sample_badge")
)
