package com.jorgelillo.whoslying.ui.screens

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.TextAutoSize
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.jorgelillo.core.designsystem.LilloBigButton
import com.jorgelillo.core.designsystem.LilloIllustration
import com.jorgelillo.core.designsystem.LilloPage
import com.jorgelillo.core.designsystem.entrance
import com.jorgelillo.core.designsystem.isShortScreen
import com.jorgelillo.whoslying.R
import com.jorgelillo.whoslying.domain.Game
import com.jorgelillo.whoslying.domain.Role
import com.jorgelillo.whoslying.ui.theme.Neon
import com.jorgelillo.whoslying.ui.theme.NightStage
import kotlinx.coroutines.delay

/** Clue round: who starts, the optional countdown and the way to the vote. */
@Composable
internal fun DebateScreen(
    game: Game,
    /** Players still in. Passed in (not read from the mutable [game]) so the screen recomposes. */
    alive: Set<String>,
    discussionSeconds: Int,
    onVote: () -> Unit,
    onTimeUp: () -> Unit,
    onRevealAll: () -> Unit,
    onQuit: () -> Unit
) {
    NightStage {
        val timer = rememberRoundTimer(discussionSeconds, alive.size, onTimeUp)
        LilloPage(
            title = null,
            onBack = onQuit,
            sideActionsWhenShort = true,
            background = Neon.RevealBackdrop,
            bottom = {
                LilloBigButton(
                    stringResource(R.string.vote_button),
                    onVote,
                    modifier = Modifier.testTag("go_vote"),
                    color = Neon.Go,
                    contentColor = Neon.OnFill
                )
                TextButton(
                    onClick = onRevealAll,
                    modifier = Modifier.align(Alignment.CenterHorizontally).testTag("reveal_all")
                ) {
                    Text(stringResource(R.string.vote_reveal_all), color = Color.White.copy(alpha = 0.75f))
                }
            },
            readable = true
        ) {
            val short = isShortScreen()
            // After the first vote, the next round starts with whoever is still in.
            val starter =
                game.starter.takeIf { it in alive }
                    ?: game.cards.first { it.player in alive && it.role != Role.JOURNALIST }.player
            val intro = @Composable {
                LilloIllustration(R.drawable.art_debate, if (short) 72.dp else 120.dp, Modifier.entrance())
                Text(
                    stringResource(R.string.debate_title),
                    color = Color.White,
                    style = MaterialTheme.typography.headlineMedium,
                    fontWeight = FontWeight.Black
                )
                Text(
                    stringResource(R.string.debate_desc),
                    color = Color.White.copy(alpha = 0.85f),
                    textAlign = TextAlign.Center,
                    modifier = Modifier.padding(top = 6.dp)
                )
                Text(
                    stringResource(R.string.countdown_starts, starter),
                    color = Neon.AmberText,
                    style = MaterialTheme.typography.titleLarge,
                    fontWeight = FontWeight.Bold,
                    modifier = Modifier.padding(top = 12.dp)
                )
            }
            val clock = @Composable {
                if (timer != null) {
                    CircularTimer(timer)
                } else {
                    Avatar(starter, game.cards.map { it.player }, 120.dp, Modifier.entrance(150), ring = Neon.Amber)
                    Text(
                        stringResource(R.string.debate_no_timer),
                        color = Color.White,
                        textAlign = TextAlign.Center,
                        modifier = Modifier.padding(top = 12.dp)
                    )
                }
            }
            val gone = @Composable {
                val out = game.cards.filter { it.player !in alive }
                if (out.isNotEmpty()) {
                    val labels = Role.entries.associateWith { roleLabel(it).lowercase() }
                    Text(
                        stringResource(
                            R.string.debate_out,
                            out.joinToString {
                                "${it.player} (${labels.getValue(it.role)})"
                            }
                        ),
                        color = Color.White.copy(alpha = 0.7f),
                        style = MaterialTheme.typography.bodySmall,
                        textAlign = TextAlign.Center,
                        modifier = Modifier.padding(top = 20.dp).testTag("debate_out")
                    )
                }
            }
            // Above the two layouts, so folding or turning keeps them.
            val scroll = rememberScrollState()
            val clockScroll = rememberScrollState()
            if (short) {
                // Landscape and handhelds: the clock beside the text, or it falls below the fold.
                Row(
                    Modifier.weight(1f).fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(24.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column(
                        Modifier.weight(1f).verticalScroll(scroll),
                        horizontalAlignment = Alignment.CenterHorizontally
                    ) {
                        intro()
                        gone()
                    }
                    Column(
                        Modifier.weight(1f).verticalScroll(clockScroll),
                        horizontalAlignment = Alignment.CenterHorizontally
                    ) { clock() }
                }
            } else {
                Column(
                    Modifier.weight(1f).fillMaxWidth().verticalScroll(scroll),
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    intro()
                    Spacer(Modifier.height(24.dp))
                    clock()
                    gone()
                }
            }
        }
    }
}

/** Big round countdown. Tap to pause or resume, "+1 min" to extend it; at zero it beeps and the vote is forced. */
@Composable
private fun CircularTimer(timer: DiscussionTimer) {
    val left = timer.left
    val color = when {
        timer.isUp -> Neon.Pink
        left <= 10 -> Neon.Amber
        else -> Color.White
    }
    BoxWithConstraints(contentAlignment = Alignment.TopCenter) {
        val ring = minOf(maxWidth, 260.dp) * 0.75f
        // Two lines of the hint need a wide ring; in a small one, or with large text, it goes below, whole.
        val hintInside = ring >= HINT_RING * LocalDensity.current.fontScale
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            // The ring and its hint are one button, wherever the hint sits.
            Column(
                Modifier
                    .clip(if (hintInside) CircleShape else MaterialTheme.shapes.large)
                    .clickable(
                        enabled = !timer.isUp,
                        onClickLabel = stringResource(
                            if (timer.paused) R.string.timer_action_resume else R.string.timer_action_pause
                        )
                    ) { timer.toggle() }
                    .testTag("timer"),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Box(
                    Modifier.size(ring),
                    contentAlignment = Alignment.Center
                ) {
                    Canvas(Modifier.fillMaxSize().padding(8.dp)) {
                        val stroke = 12.dp.toPx()
                        drawCircle(Color.Black.copy(alpha = 0.18f), radius = size.minDimension / 2 - stroke / 2)
                        drawCircle(
                            Color.White.copy(alpha = 0.2f),
                            radius = size.minDimension / 2 - stroke / 2,
                            style = Stroke(stroke)
                        )
                        drawArc(
                            color = color,
                            startAngle = -90f,
                            sweepAngle = 360f * timer.fraction,
                            useCenter = false,
                            topLeft = Offset(stroke / 2, stroke / 2),
                            size = Size(size.width - stroke, size.height - stroke),
                            style = Stroke(stroke, cap = StrokeCap.Round)
                        )
                    }
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(
                            timer.clock,
                            color = color,
                            fontWeight = FontWeight.Black,
                            maxLines = 1,
                            softWrap = false,
                            autoSize = TextAutoSize.StepBased(minFontSize = 20.sp, maxFontSize = 64.sp),
                            modifier = Modifier.padding(horizontal = 24.dp)
                        )
                        if (hintInside) TimerHint(timer, Modifier.padding(horizontal = 32.dp))
                    }
                }
                if (!hintInside) {
                    // Clear of the button's rounded corners, which would cut its ends.
                    TimerHint(timer, Modifier.padding(start = 16.dp, top = 4.dp, end = 16.dp, bottom = 10.dp))
                }
            }
            MoreTime(timer, Color.White)
        }
    }
}

/** What a tap on the ring does, or that the time is up. */
@Composable
private fun TimerHint(timer: DiscussionTimer, modifier: Modifier = Modifier) = Text(
    stringResource(
        when {
            timer.isUp -> R.string.timer_up
            timer.paused -> R.string.timer_paused
            else -> R.string.timer_pause
        }
    ),
    color = if (timer.isUp) Neon.PinkText else Color.White.copy(alpha = 0.8f),
    fontSize = 12.sp,
    lineHeight = 16.sp,
    fontWeight = if (timer.isUp) FontWeight.Bold else null,
    textAlign = TextAlign.Center,
    modifier = modifier
)

/** The narrowest ring that holds the clock and two lines of its hint, at the default text size. */
private val HINT_RING = 180.dp

/** Another minute for a discussion that is still alive. */
@Composable
internal fun MoreTime(timer: DiscussionTimer, color: Color) {
    TextButton(onClick = timer::extend, enabled = !timer.isUp, modifier = Modifier.testTag("timer_more")) {
        Text(stringResource(R.string.timer_more), color = color, fontWeight = FontWeight.Bold)
    }
}

/** "Time's up!" for a moment, then straight to the vote. */
@Composable
internal fun TimeUpScreen(onDone: () -> Unit) {
    NightStage {
        val done by rememberUpdatedState(onDone)
        LaunchedEffect(Unit) {
            delay(1_800)
            done()
        }
        BackHandler {}
        LilloPage(title = null, onBack = null, background = Neon.RevealBackdrop, readable = true) {
            val short = isShortScreen()
            Column(
                Modifier.weight(1f).fillMaxWidth(),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.Center
            ) {
                LilloIllustration(R.drawable.art_timeup, if (short) 96.dp else 180.dp, Modifier.entrance())
                Text(
                    stringResource(R.string.time_up),
                    color = Color.White,
                    fontSize = if (short) 36.sp else 44.sp,
                    lineHeight = if (short) 40.sp else 50.sp,
                    fontWeight = FontWeight.Black,
                    textAlign = TextAlign.Center,
                    modifier = Modifier.padding(top = 16.dp).testTag("time_up")
                )
            }
        }
    }
}
