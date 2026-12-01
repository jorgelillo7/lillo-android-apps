package com.jorgelillo.whoslying.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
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
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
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
import com.jorgelillo.core.designsystem.LilloDisplayFamily
import com.jorgelillo.core.designsystem.LilloIllustration
import com.jorgelillo.core.designsystem.LilloPage
import com.jorgelillo.core.designsystem.entrance
import com.jorgelillo.core.designsystem.isShortScreen
import com.jorgelillo.core.designsystem.isWideScreen
import com.jorgelillo.whoslying.R
import com.jorgelillo.whoslying.domain.Elimination
import com.jorgelillo.whoslying.domain.Game
import com.jorgelillo.whoslying.domain.Outcome
import com.jorgelillo.whoslying.domain.Role
import com.jorgelillo.whoslying.ui.DrawStroke
import com.jorgelillo.whoslying.ui.theme.Neon
import com.jorgelillo.whoslying.ui.theme.NightStage

/** End of the game: who won, the words, who was who, and confetti when someone won. */
@Composable
internal fun ResultScreen(
    game: Game,
    lastElimination: Elimination?,
    drawing: List<DrawStroke>,
    onShareDrawing: () -> Unit,
    /** Rounds left in the match after this game; null when there is no limit. */
    roundsLeft: Int?,
    onSeeWinner: () -> Unit,
    onReport: (() -> Unit)?,
    /** Goes to the ranking, which then starts the next round. */
    onContinue: () -> Unit,
    onHome: () -> Unit
) {
    NightStage {
        val outcome = game.outcome
        val impostors = game.cards.filter { it.role == Role.IMPOSTOR }
        val journalists = game.cards.filter { it.role == Role.JOURNALIST }
        val (art, title, subtitle) = when (outcome) {
            Outcome.CiviliansWin -> Triple(
                R.drawable.art_win_civilians,
                pluralStringResource(R.plurals.result_caught, impostors.size + journalists.size),
                stringResource(R.string.result_sub_civilians)
            )

            Outcome.JournalistGuessed -> Triple(
                R.drawable.art_win_journalist,
                stringResource(R.string.result_journalist_guessed),
                stringResource(R.string.result_sub_journalist)
            )

            Outcome.ImpostorGuessed -> Triple(
                R.drawable.art_win_impostors,
                stringResource(R.string.result_impostor_guessed),
                stringResource(R.string.result_sub_journalist)
            )

            Outcome.NoCivilians -> Triple(
                R.drawable.art_win_impostors,
                stringResource(R.string.result_nobody),
                stringResource(R.string.result_sub_nobody)
            )

            Outcome.EndedEarly -> Triple(
                R.drawable.art_home,
                stringResource(R.string.result_ended),
                stringResource(R.string.result_sub_ended)
            )

            is Outcome.InfiltratorsWin -> Triple(
                if (Role.IMPOSTOR in outcome.roles) R.drawable.art_win_impostors else R.drawable.art_win_journalist,
                when (outcome.roles) {
                    setOf(Role.JOURNALIST) -> stringResource(R.string.result_journalists)
                    setOf(Role.IMPOSTOR) -> stringResource(R.string.result_impostors)
                    else -> stringResource(R.string.result_impostors_journalists)
                },
                if (lastElimination?.role ==
                    Role.CIVILIAN
                ) {
                    stringResource(R.string.result_sub_infiltrators_vote)
                } else {
                    stringResource(R.string.result_sub_infiltrators)
                }
            )

            null -> Triple(R.drawable.art_home, "", "")
        }
        val background = when (outcome) {
            Outcome.CiviliansWin -> Neon.CiviliansBackdrop

            Outcome.JournalistGuessed -> Neon.JournalistBackdrop

            Outcome.ImpostorGuessed -> Neon.ImpostorsBackdrop

            is Outcome.InfiltratorsWin -> if (Role.IMPOSTOR in
                outcome.roles
            ) {
                Neon.ImpostorsBackdrop
            } else {
                Neon.JournalistBackdrop
            }

            else -> Neon.RevealBackdrop
        }
        Box(Modifier.fillMaxSize()) {
            LilloPage(
                title = null,
                onBack = null,
                sideActionsWhenShort = true,
                background = background,
                bottom = {
                    if (roundsLeft == 0) {
                        LilloBigButton(
                            stringResource(R.string.result_see_winner),
                            onSeeWinner,
                            modifier = Modifier.testTag("see_winner"),
                            color = Neon.Amber,
                            contentColor = Neon.OnFill
                        )
                    } else {
                        LilloBigButton(
                            stringResource(R.string.continue_),
                            onContinue,
                            modifier = Modifier.testTag("play_again"),
                            color = Neon.Go,
                            contentColor = Neon.OnFill
                        )
                    }
                    TextButton(
                        onClick = onHome,
                        modifier = Modifier.align(Alignment.CenterHorizontally).testTag("home")
                    ) {
                        Text(stringResource(R.string.home), color = Color.White.copy(alpha = 0.85f))
                    }
                },
                readable = true
            ) {
                Column(
                    Modifier.weight(1f).fillMaxWidth().verticalScroll(rememberScrollState()),
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    LilloIllustration(art, if (isShortScreen()) 110.dp else 200.dp, Modifier.entrance())
                    Text(
                        title,
                        color = Color.White,
                        fontSize = 38.sp,
                        lineHeight = 44.sp,
                        fontFamily = LilloDisplayFamily,
                        fontWeight = FontWeight.Black,
                        textAlign = TextAlign.Center,
                        modifier = Modifier.padding(top = 8.dp).testTag("result_title")
                    )
                    Text(
                        subtitle,
                        color = Color.White.copy(alpha = 0.9f),
                        style = MaterialTheme.typography.titleMedium,
                        textAlign = TextAlign.Center,
                        modifier = Modifier.padding(top = 8.dp)
                    )
                    if (roundsLeft != null && roundsLeft > 0) {
                        Text(
                            pluralStringResource(R.plurals.scores_rounds_left, roundsLeft, roundsLeft),
                            color = Color.White,
                            fontWeight = FontWeight.Bold,
                            modifier = Modifier.padding(
                                top = 6.dp
                            ).clip(
                                CircleShape
                            ).background(Color.Black.copy(alpha = 0.2f)).padding(horizontal = 14.dp, vertical = 4.dp)
                        )
                    }
                    Spacer(Modifier.height(20.dp))
                    val facts = buildList {
                        add(stringResource(R.string.result_secret_word) to game.civilianWord)
                        impostors.firstNotNullOfOrNull { it.word ?: it.hint }?.let { decoy ->
                            add(stringResource(R.string.result_decoy) to decoy)
                        }
                        if (impostors.isNotEmpty() && impostors.size < game.cards.size) {
                            add(
                                pluralStringResource(R.plurals.result_impostors_label, impostors.size) to
                                    impostors.joinToString { it.player }
                            )
                        }
                        if (journalists.isNotEmpty()) {
                            add(stringResource(R.string.role_journalist) to journalists.joinToString { it.player })
                        }
                    }
                    ResultPanel {
                        if (isWideScreen()) {
                            // Tablets sideways: the facts side by side, so none falls below the buttons.
                            Row(Modifier.fillMaxWidth().testTag("result_facts_row")) {
                                facts.forEach { (label, value) ->
                                    Column(Modifier.weight(1f), horizontalAlignment = Alignment.CenterHorizontally) {
                                        LabelValue(label, value, first = true)
                                    }
                                }
                            }
                        } else {
                            facts.forEachIndexed { i, (label, value) -> LabelValue(label, value, first = i == 0) }
                        }
                    }
                    if (drawing.isNotEmpty()) {
                        Spacer(Modifier.height(12.dp))
                        ResultPanel {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Text(
                                    stringResource(R.string.result_drawing),
                                    color = Color.White.copy(alpha = 0.7f),
                                    style = MaterialTheme.typography.labelLarge,
                                    modifier = Modifier.weight(1f)
                                )
                                TextButton(onClick = onShareDrawing, modifier = Modifier.testTag("share_drawing")) {
                                    Text("↗ " + stringResource(R.string.result_share), color = Color.White)
                                }
                            }
                            DrawingPreview(drawing, Modifier.fillMaxWidth(0.8f).padding(top = 6.dp))
                        }
                    }
                    Spacer(Modifier.height(12.dp))
                    ResultPanel {
                        Text(
                            stringResource(R.string.result_roles),
                            color = Color.White.copy(alpha = 0.7f),
                            style = MaterialTheme.typography.labelLarge
                        )
                        // Name and role on one line, the word under the name: a long word never squeezes
                        // the name into pieces ("Fr / an / co").
                        game.cards.forEach { card ->
                            Row(
                                Modifier.fillMaxWidth().padding(top = 8.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Avatar(card.player, game.cards.map { it.player }, 36.dp, ring = roleColor(card.role))
                                Spacer(Modifier.width(12.dp))
                                Column(Modifier.weight(1f)) {
                                    Text(
                                        card.player,
                                        color = Color.White,
                                        fontWeight = FontWeight.SemiBold,
                                        maxLines = 1,
                                        overflow = TextOverflow.Ellipsis
                                    )
                                    Text(
                                        card.word ?: card.hint?.let { stringResource(R.string.result_hint_word, it) }
                                            ?: "—",
                                        color = Color.White.copy(alpha = 0.7f),
                                        style = MaterialTheme.typography.bodySmall
                                    )
                                }
                                Spacer(Modifier.width(10.dp))
                                Text(roleLabel(card.role), color = roleColor(card.role), fontWeight = FontWeight.Bold)
                            }
                        }
                    }
                    if (onReport != null) {
                        TextButton(onClick = onReport, modifier = Modifier.padding(top = 8.dp).testTag("report")) {
                            Text(
                                stringResource(R.string.report_action),
                                color = Color.White.copy(alpha = 0.85f)
                            )
                        }
                    }
                }
            }
            if (outcome != null && outcome != Outcome.EndedEarly) ConfettiRain(Neon.Confetti, Modifier.fillMaxSize())
        }
    }
}

@Composable
private fun ResultPanel(content: @Composable () -> Unit) {
    Column(
        Modifier.fillMaxWidth().clip(
            MaterialTheme.shapes.large
        ).background(Color.Black.copy(alpha = 0.25f)).padding(18.dp),
        horizontalAlignment = Alignment.CenterHorizontally
    ) { content() }
}

@Composable
private fun ColumnScope.LabelValue(label: String, value: String, first: Boolean = false) {
    if (!first) {
        HorizontalDivider(Modifier.padding(top = 10.dp, bottom = 4.dp), color = Color.White.copy(alpha = 0.18f))
    }
    Text(
        label,
        color = Color.White.copy(alpha = 0.7f),
        style = MaterialTheme.typography.labelLarge,
        modifier = Modifier.padding(top = 6.dp)
    )
    Text(value, color = Color.White, fontSize = 26.sp, fontWeight = FontWeight.Black, textAlign = TextAlign.Center)
}

@Composable
internal fun roleLabel(role: Role): String = stringResource(
    when (role) {
        Role.CIVILIAN -> R.string.role_civilian
        Role.IMPOSTOR -> R.string.role_impostor
        Role.JOURNALIST -> R.string.role_journalist
    }
)

@Composable
internal fun roleColor(role: Role): Color = when (role) {
    Role.CIVILIAN -> Neon.Turquoise
    Role.IMPOSTOR -> Neon.PinkText
    Role.JOURNALIST -> Neon.AmberText
}
