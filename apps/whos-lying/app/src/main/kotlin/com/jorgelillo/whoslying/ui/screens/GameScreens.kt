package com.jorgelillo.whoslying.ui.screens

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectVerticalDragGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.KeyboardArrowUp
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.ExperimentalComposeUiApi
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.TransformOrigin
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.testTagsAsResourceId
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.jorgelillo.core.designsystem.LilloBigButton
import com.jorgelillo.core.designsystem.LilloIllustration
import com.jorgelillo.core.designsystem.LilloPage
import com.jorgelillo.core.designsystem.TestTagsAsResourceIds
import com.jorgelillo.core.designsystem.animationsEnabled
import com.jorgelillo.core.designsystem.entrance
import com.jorgelillo.whoslying.R
import com.jorgelillo.whoslying.domain.Card
import com.jorgelillo.whoslying.domain.Game
import com.jorgelillo.whoslying.domain.Role
import com.jorgelillo.whoslying.ui.theme.Neon
import com.jorgelillo.whoslying.ui.theme.NightStage
import kotlin.math.roundToInt
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

/** Dialogs live in their own window: expose their test tags as resource ids too. */
internal val DialogTags = TestTagsAsResourceIds

/**
 * Pass-the-phone reveal. The word sits under a curtain the player slides up while holding it; on
 * release it drops back on its own, so the word is visible as briefly as possible. "Next player"
 * only shows up once the curtain has been lifted.
 */
@Composable
internal fun RevealScreen(game: Game, onDone: () -> Unit, onQuit: () -> Unit) {
    NightStage {
        var index by rememberSaveable(game) { mutableIntStateOf(0) }
        var peeked by rememberSaveable(game) { mutableStateOf(false) }
        val haptics = LocalHapticFeedback.current
        val card = game.cards[index]
        val lift = remember(index) { Animatable(0f) }
        val scope = rememberCoroutineScope()

        LilloPage(
            title = stringResource(R.string.reveal_counter, index + 1, game.cards.size),
            onBack = onQuit,
            background = Neon.RevealBackdrop,
            bottom = {
                if (peeked) {
                    LilloBigButton(stringResource(R.string.reveal_hide), {
                        peeked = false
                        if (index == game.cards.lastIndex) onDone() else index++
                    }, color = Neon.Go, contentColor = Neon.OnFill, modifier = Modifier.testTag("hide"))
                } else {
                    Spacer(Modifier.height(60.dp))
                }
            },
            readable = true
        ) {
            // Clipped so the lifted curtain never covers the header.
            BoxWithConstraints(Modifier.weight(1f).fillMaxWidth().clipToBounds()) {
                val height = constraints.maxHeight.toFloat()
                // Short screens (landscape phones, handhelds like the AYN Thor) and large text: the portrait goes
                // beside the text, so the word always fits. The full card is a 220dp portrait plus ~340dp of text at 1x.
                val compact = maxHeight < 220.dp + 340.dp * LocalDensity.current.fontScale
                Box(Modifier.fillMaxSize().padding(bottom = 8.dp), contentAlignment = Alignment.BottomCenter) {
                    SecretCard(card, compact, revealed = peeked)
                }
                Column(
                    Modifier
                        .fillMaxSize()
                        .offset { IntOffset(0, -lift.value.roundToInt()) }
                        .clip(MaterialTheme.shapes.extraLarge)
                        .background(Neon.Curtain)
                        .border(2.dp, Color.White.copy(alpha = 0.25f), MaterialTheme.shapes.extraLarge)
                        .pointerInput(index) {
                            val drop: () -> Unit = {
                                scope.launch {
                                    lift.animateTo(0f, spring(dampingRatio = Spring.DampingRatioMediumBouncy))
                                }
                            }
                            detectVerticalDragGestures(onDragEnd = drop, onDragCancel = drop) { change, dy ->
                                change.consume()
                                scope.launch {
                                    lift.snapTo((lift.value - dy).coerceIn(0f, height * 0.85f))
                                    if (lift.value > height * PEEK_SHARE && !peeked) {
                                        // A tick under the finger: the word is showing now.
                                        haptics.performHapticFeedback(HapticFeedbackType.GestureThresholdActivate)
                                        peeked = true
                                    }
                                }
                            }
                        }
                        .testTag("tap_to_reveal"),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.Center
                ) {
                    if (compact) {
                        // Short screens: side by side, so the whole instruction fits.
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            modifier = Modifier.padding(horizontal = 24.dp)
                        ) {
                            LilloIllustration(R.drawable.art_home, 104.dp)
                            Spacer(Modifier.width(24.dp))
                            Column {
                                Text(
                                    stringResource(R.string.reveal_pass_to),
                                    color = Color.White.copy(alpha = 0.8f),
                                    style = MaterialTheme.typography.titleMedium
                                )
                                Text(
                                    card.player,
                                    style = MaterialTheme.typography.headlineLarge,
                                    fontWeight = FontWeight.Black,
                                    color = Color.White
                                )
                                Spacer(Modifier.height(6.dp))
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    SwipeUpHint(24.dp)
                                    Text(
                                        stringResource(R.string.reveal_tap),
                                        color = Color.White,
                                        style = MaterialTheme.typography.bodyMedium
                                    )
                                }
                            }
                        }
                    } else {
                        Text(
                            stringResource(R.string.reveal_pass_to),
                            color = Color.White.copy(alpha = 0.8f),
                            style = MaterialTheme.typography.titleMedium
                        )
                        Text(
                            card.player,
                            style = MaterialTheme.typography.displayLarge,
                            fontWeight = FontWeight.Black,
                            color = Color.White,
                            textAlign = TextAlign.Center,
                            modifier = Modifier.padding(horizontal = 16.dp)
                        )
                        Spacer(Modifier.height(20.dp))
                        LilloIllustration(R.drawable.art_home, 240.dp, Modifier.entrance())
                        Spacer(Modifier.height(16.dp))
                        SwipeUpHint(48.dp)
                        Text(
                            stringResource(R.string.reveal_tap),
                            color = Color.White,
                            style = MaterialTheme.typography.titleMedium,
                            textAlign = TextAlign.Center,
                            modifier = Modifier.padding(horizontal = 24.dp)
                        )
                    }
                }
            }
        }
    }
}

/** An arrow pointing up that bobs gently (still with animations off): drag the curtain up. */
@Composable
private fun SwipeUpHint(size: Dp) {
    val bob = if (animationsEnabled()) {
        val transition = rememberInfiniteTransition(label = "hint")
        transition.animateFloat(
            0f,
            -8f,
            infiniteRepeatable(tween(700), RepeatMode.Reverse),
            label = "bob"
        ).value
    } else {
        0f
    }
    Icon(
        Icons.Filled.KeyboardArrowUp,
        contentDescription = null,
        tint = Color.White,
        modifier = Modifier.size(size).offset { IntOffset(0, (bob * density).roundToInt()) }
    )
}

/** How far the curtain must be lifted (share of its height) to count as "seen". */
private const val PEEK_SHARE = 0.22f

@Composable
internal fun SecretCard(card: Card, compact: Boolean, revealed: Boolean = true) {
    val noWord = card.word == null
    val accent = when {
        !card.knowsRole -> Neon.Turquoise
        card.role == Role.CIVILIAN -> Neon.Turquoise
        card.role == Role.JOURNALIST -> Neon.Amber
        else -> Neon.Pink
    }
    // Mysterious: everyone who does not know their role gets the same sealed envelope, so the art gives nothing away.
    val portrait = if (card.knowsRole) Art.role(card.role) else R.drawable.role_secret
    val animate = animationsEnabled()
    val pop by animateFloatAsState(
        if (revealed || !animate) 1f else 0.8f,
        spring(dampingRatio = Spring.DampingRatioMediumBouncy, stiffness = Spring.StiffnessLow),
        label = "portrait"
    )
    // The card turns face up as the curtain passes the peek line: edge-on (90°) until then.
    val flip by animateFloatAsState(
        if (revealed || !animate) 0f else 90f,
        tween(durationMillis = 420),
        label = "flip"
    )
    val shape = MaterialTheme.shapes.extraLarge
    Column(
        Modifier
            .fillMaxWidth()
            .graphicsLayer {
                rotationY = flip
                cameraDistance = 16 * density
            }
            .clip(shape)
            .background(Neon.Night)
            .border(3.dp, accent, shape),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        if (compact) {
            Row(
                Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 10.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                LilloIllustration(
                    portrait,
                    96.dp,
                    Modifier.background(glow(accent)).graphicsLayer {
                        scaleX = pop
                        scaleY = pop
                    }
                )
                Spacer(Modifier.width(12.dp))
                Column(Modifier.weight(1f), horizontalAlignment = Alignment.CenterHorizontally) {
                    SecretCardText(card, accent, noWord, compact = true)
                }
            }
        } else {
            Box(
                Modifier.fillMaxWidth().background(Neon.roleGlow(accent)).padding(top = 16.dp),
                contentAlignment = Alignment.BottomCenter
            ) {
                LilloIllustration(
                    portrait,
                    220.dp,
                    Modifier.graphicsLayer {
                        scaleX = pop
                        scaleY = pop
                        transformOrigin = TransformOrigin(0.5f, 1f)
                    }
                )
            }
            Column(
                Modifier.fillMaxWidth().padding(horizontal = 20.dp, vertical = 18.dp),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Text(card.player, color = Neon.Muted, style = MaterialTheme.typography.titleMedium)
                SecretCardText(card, accent, noWord, compact = false)
            }
        }
    }
}

@Composable
private fun ColumnScope.SecretCardText(card: Card, accent: Color, noWord: Boolean, compact: Boolean) {
    if (card.knowsRole) {
        Text(
            when (card.role) {
                Role.CIVILIAN -> stringResource(R.string.role_civilian)
                Role.IMPOSTOR -> stringResource(R.string.reveal_you_are_impostor)
                Role.JOURNALIST -> stringResource(R.string.reveal_you_are_journalist)
            },
            color = accent,
            style = if (compact) MaterialTheme.typography.titleLarge else MaterialTheme.typography.headlineMedium,
            fontWeight = FontWeight.Black,
            textAlign = TextAlign.Center,
            modifier = Modifier.testTag("secret_role")
        )
    }
    if (noWord) {
        val hint = card.hint
        Text(
            if (hint != null) {
                stringResource(R.string.reveal_hint, hint)
            } else {
                stringResource(
                    if (card.role == Role.JOURNALIST) R.string.reveal_journalist_desc else R.string.reveal_impostor_desc
                )
            },
            color = if (hint != null) Color.White else Neon.Ink,
            style = if (hint != null) {
                if (compact) MaterialTheme.typography.titleLarge else MaterialTheme.typography.headlineSmall
            } else if (compact) {
                MaterialTheme.typography.bodySmall
            } else {
                MaterialTheme.typography.bodyLarge
            },
            fontWeight = if (hint != null) FontWeight.Bold else null,
            textAlign = TextAlign.Center,
            modifier = Modifier.padding(top = if (compact) 2.dp else 8.dp).testTag("secret_hint")
        )
    } else {
        // Mysterious impostors also land here: the same layout as civilians, so nothing gives them away.
        Text(stringResource(R.string.reveal_your_word), color = Neon.Muted)
        Text(
            card.word.orEmpty(),
            color = accent,
            fontSize = if (compact) 32.sp else 48.sp,
            fontWeight = FontWeight.Black,
            textAlign = TextAlign.Center,
            lineHeight = if (compact) 36.sp else 52.sp,
            modifier = Modifier.padding(vertical = if (compact) 2.dp else 4.dp).testTag("secret_word")
        )
    }
}

/** "X starts. Get ready! 3, 2, 1" before the clue round. */
@Composable
internal fun CountdownScreen(starter: String, onDone: () -> Unit) {
    NightStage {
        var count by rememberSaveable { mutableIntStateOf(3) }
        val done by rememberUpdatedState(onDone)
        LaunchedEffect(Unit) {
            while (count > 0) {
                delay(1000)
                count--
            }
            done()
        }
        LilloPage(title = null, onBack = null, background = Neon.RevealBackdrop, readable = true) {
            Spacer(Modifier.weight(1f))
            Text(
                stringResource(R.string.countdown_starts, starter),
                color = Neon.AmberText,
                style = MaterialTheme.typography.headlineLarge,
                fontWeight = FontWeight.Black,
                textAlign = TextAlign.Center,
                modifier = Modifier.fillMaxWidth()
            )
            Text(
                stringResource(R.string.countdown_ready),
                color = Color.White,
                style = MaterialTheme.typography.headlineLarge,
                fontWeight = FontWeight.Black,
                textAlign = TextAlign.Center,
                modifier = Modifier.fillMaxWidth()
            )
            AnimatedContent(count, transitionSpec = {
                scaleIn(initialScale = 1.6f) + fadeIn() togetherWith fadeOut()
            }, modifier = Modifier.fillMaxWidth(), label = "count") {
                Text(
                    "${it.coerceAtLeast(1)}",
                    color = Color.White,
                    fontSize = 180.sp,
                    fontWeight = FontWeight.Black,
                    textAlign = TextAlign.Center,
                    modifier = Modifier.fillMaxWidth()
                )
            }
            Spacer(Modifier.weight(1.4f))
        }
    }
}
