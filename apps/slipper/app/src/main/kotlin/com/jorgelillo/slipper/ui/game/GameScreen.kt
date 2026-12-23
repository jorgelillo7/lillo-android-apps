package com.jorgelillo.slipper.ui.game

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshotFlow
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.platform.LocalWindowInfo
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.ProgressBarRangeInfo
import androidx.compose.ui.semantics.progressBarRangeInfo
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.compose.LifecycleEventEffect
import androidx.lifecycle.viewmodel.compose.viewModel
import com.jorgelillo.core.designsystem.isShortScreen
import com.jorgelillo.slipper.R
import com.jorgelillo.slipper.domain.Demo
import com.jorgelillo.slipper.domain.Engine
import com.jorgelillo.slipper.domain.EventKind
import com.jorgelillo.slipper.domain.GameConfig
import com.jorgelillo.slipper.domain.Input
import com.jorgelillo.slipper.domain.KidSkin
import com.jorgelillo.slipper.domain.PowerKind
import com.jorgelillo.slipper.domain.SlipperSkin
import com.jorgelillo.slipper.domain.World
import com.jorgelillo.slipper.ui.formatScore
import com.jorgelillo.slipper.ui.theme.Kitchen
import kotlin.math.ceil
import kotlin.math.min
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.first

/** The finger, between frames: a touch is one [tapped] step, [holding] while it stays down. */
private class Finger {
    var tapped = false
    var holding = false

    fun take(): Input = Input(tapped, holding).also { tapped = false }
}

/**
 * A run outlives the composition: turning the phone recreates the screen, not the run. Scoped to
 * the run's back stack entry, so a new run starts fresh.
 */
internal class RunState : ViewModel() {
    var world: World? = null
    var paused = false

    /** Back was pressed on the paused run and it was banked: once, however many times back is pressed. */
    var left = false

    /** Demo: the next of [Demo.STOPS] to stand still at, and whether it is standing still now. */
    var stop = 0
    var held = false

    /** The power-up being explained, and when (run time) it was picked up. */
    var tip: Pair<PowerKind, Double>? = null
}

/** How long a power-up's explanation stays on screen (s). */
private const val TIP_SECONDS = 3.5

/** How long the caught moment stays on screen before the result. */
private const val CAUGHT_PAUSE_MS = 900L

/** A hit freezes the action this long: the moment reads, and it feels like a hit. */
private const val HIT_PAUSE_NANOS = 70_000_000L

/** The tap hint and the challenge or run-of-the-day banner disappear after this many seconds. */
private const val HINT_SECONDS = 3.0

/** The words that pop up over the action, in the phone's language. */
@Composable
internal fun sceneLabels() = SceneLabels(
    nearMiss = stringResource(R.string.pop_near_miss),
    ouch = stringResource(R.string.pop_ouch),
    blocked = stringResource(R.string.pop_blocked),
    sandwich = stringResource(R.string.pop_sandwich),
    skates = stringResource(R.string.pop_skates),
    tupper = stringResource(R.string.pop_tupper),
    remote = stringResource(R.string.pop_remote),
    crash = stringResource(R.string.pop_crash),
    jumpIt = stringResource(R.string.lesson_jump),
    stayDown = stringResource(R.string.lesson_stay_down)
)

/**
 * A run: the engine stepped at its fixed rate on every frame (catching up after slow frames, up to
 * a limit), drawn by [GameScene]. Anywhere on the screen is the jump button. New events play their
 * sound, vibrate on hits and freeze the action for a moment. Back pauses the run, and a second one
 * leaves it ([onLeave]).
 */
@Composable
internal fun GameScreen(
    seed: Long,
    target: Int?,
    daily: Boolean,
    skin: SlipperSkin,
    muted: Boolean,
    /** Loaded once for the whole app ([rememberSounds]): a pool made per run would miss its first sounds. */
    sounds: Sounds?,
    kidSkin: KidSkin = KidSkin.CLASSIC,
    /** The first run ever: two slow teaching throws open it. */
    lesson: Boolean = false,
    /** Power-ups not yet explained: the first one picked up gets a line saying what it does. */
    tips: Set<PowerKind> = emptySet(),
    onExplainPower: (PowerKind) -> Unit = {},
    /** The store screenshots' demo: [Demo.input] plays, standing still at each of [Demo.STOPS] until a tap. */
    pilot: Boolean = false,
    /** The player left the run, paused, at this moment of it. */
    onLeave: (World) -> Unit = {},
    onCatch: (World) -> Unit
) {
    val sprites = rememberGameSprites()
    val haptics = LocalHapticFeedback.current
    val finger = remember { Finger() }
    val run: RunState = viewModel(key = "run-$seed")
    var world by remember(seed) { mutableStateOf(run.world ?: Engine.start(seed, lesson)) }
    var tip by remember(seed) { mutableStateOf(run.tip) }
    var held by remember(seed) { mutableStateOf(run.held) }
    val unexplained by rememberUpdatedState(tips)
    val seen by rememberUpdatedState(onExplainPower)
    // The run lives in memory only: when the system closed the app meanwhile, the same seed waits at its
    // start instead of running off unseen.
    var started by rememberSaveable(seed) { mutableStateOf(false) }
    var paused by remember(seed) { mutableStateOf(run.paused || (started && run.world == null)) }
    LaunchedEffect(seed) { started = true }
    val caught by rememberUpdatedState(onCatch)
    val quiet by rememberUpdatedState(muted)

    // An edge swipe in a one-thumb game is easily an accident: back never throws a run away unasked.
    BackHandler {
        when {
            world.over || run.left -> Unit

            !paused -> {
                paused = true
                run.paused = true
            }

            else -> {
                run.left = true
                onLeave(world)
            }
        }
    }

    // Leaving the app, a call, the notification shade: the run waits for a tap instead of going on unseen.
    LifecycleEventEffect(Lifecycle.Event.ON_PAUSE) {
        if (!world.over) paused = true
        run.paused = paused
    }
    val focused = LocalWindowInfo.current.isWindowFocused
    var wasFocused by remember { mutableStateOf(focused) }
    LaunchedEffect(focused) {
        if (wasFocused && !focused && !world.over) paused = true
        wasFocused = focused
        run.paused = paused
    }

    LaunchedEffect(seed) {
        var last = 0L
        var pending = 0.0
        var frozenUntil = 0L
        while (!world.over) {
            if (held) {
                // Standing still asks for no frames: the screen goes idle, as a screenshot tool wants.
                snapshotFlow { held }.first { !it }
                last = 0L
            }
            withFrameNanos { now ->
                if (paused || held) {
                    last = 0L
                    return@withFrameNanos
                }
                if (last != 0L && now >= frozenUntil) pending += min(0.1, (now - last) / 1e9)
                last = now
                var w = world
                while (pending >= GameConfig.STEP && !w.over) {
                    if (pilot && run.stop < Demo.STOPS.size && w.time >= Demo.STOPS[run.stop]) {
                        run.stop++
                        held = true
                        run.held = true
                        pending = 0.0
                        break
                    }
                    val next = Engine.step(w, if (pilot) Demo.input(w) else finger.take())
                    for (e in next.eventsSince(w.time)) {
                        if (!quiet) sounds?.play(e.kind, next.combo)
                        when (e.kind) {
                            EventKind.HIT, EventKind.STUMBLE, EventKind.CAUGHT -> {
                                haptics.performHapticFeedback(HapticFeedbackType.LongPress)
                                frozenUntil = now + HIT_PAUSE_NANOS
                            }

                            EventKind.NEAR_MISS, EventKind.POWER, EventKind.GOLDEN -> haptics.performHapticFeedback(
                                HapticFeedbackType.TextHandleMove
                            )

                            else -> Unit
                        }
                        val power = if (e.kind == EventKind.POWER) PowerKind.entries[e.value] else null
                        if (power != null && power in unexplained && tip?.first != power) {
                            tip = power to e.at
                            run.tip = tip
                            seen(power)
                        }
                    }
                    w = next
                    pending -= GameConfig.STEP
                    if (now < frozenUntil) pending = 0.0
                }
                world = w
                run.world = w
            }
        }
        delay(CAUGHT_PAUSE_MS)
        caught(world)
    }

    Box(
        Modifier
            .fillMaxSize()
            .testTag("game")
            .pointerInput(Unit) {
                awaitEachGesture {
                    awaitFirstDown()
                    // Left and recorded: a tap while the screen fades out must not set it running again.
                    if (run.left) return@awaitEachGesture
                    // The tap that resumes a paused (or held) run is not a jump.
                    if (paused || held) {
                        paused = false
                        run.paused = false
                        held = false
                        run.held = false
                    } else {
                        finger.tapped = true
                        finger.holding = true
                    }
                    do {
                        val event = awaitPointerEvent()
                    } while (event.changes.any { it.pressed })
                    finger.holding = false
                }
            }
    ) {
        // Read by the drawing and by the HUD's own pieces, not here: this screen would recompose every frame.
        val current = remember(seed) { { world } }
        GameScene(current, sprites, Modifier.fillMaxSize(), skin = skin, labels = sceneLabels(), kidSkin = kidSkin)
        Hud(
            current,
            target,
            daily,
            sprites,
            paused,
            kidSkin,
            tip = current.watch(tip) { w -> tip?.takeIf { w.time - it.second < TIP_SECONDS }?.first }
        )
        // For the capture script: the demo stands still at its n-th stop, ready for a screenshot.
        if (held) Box(Modifier.size(1.dp).testTag("demo_hold_${run.stop}"))
    }
}

/** One value of the run, for a composable that must recompose when that value changes, not on every frame. */
@Composable
private fun <T> (() -> World).watch(key: Any? = null, read: (World) -> T): T {
    val value by remember(this, key) { derivedStateOf { read(this()) } }
    return value
}

/**
 * Score (and combo), croquetas, the power-up, how close she is, the challenge or daily banner. On
 * short screens (landscape, handhelds) it all goes in one row: the jumps reach the top of the screen.
 */
@Composable
internal fun Hud(
    world: () -> World,
    target: Int?,
    daily: Boolean,
    sprites: GameSprites,
    paused: Boolean = false,
    kidSkin: KidSkin = KidSkin.CLASSIC,
    /** A power-up just picked up for the first time: a line says what it does. */
    tip: PowerKind? = null
) {
    val banner = when {
        target != null -> stringResource(R.string.challenge_banner, formatScore(target))
        daily -> stringResource(R.string.daily_banner)
        else -> null
    }
    val short = isShortScreen()
    val opening = world.watch { it.time < HINT_SECONDS }
    val over = world.watch { it.over }
    val watching = world.watch { it.remote > 0 }
    Column(Modifier.fillMaxSize().safeDrawingPadding().padding(if (short) 12.dp else 20.dp)) {
        if (short) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Score(world, Modifier.panel())
                ChaseMeter(
                    { world().gap },
                    sprites,
                    stringResource(R.string.chase_description),
                    Modifier.weight(1f).padding(horizontal = 8.dp).panel(),
                    watching = watching,
                    kidSkin = kidSkin
                )
                Counts(world, sprites, Modifier.panel())
            }
        } else {
            Row(Modifier.fillMaxWidth().panel(), verticalAlignment = Alignment.CenterVertically) {
                Score(world)
                Spacer(Modifier.weight(1f))
                Counts(world, sprites)
            }
            ChaseMeter(
                { world().gap },
                sprites,
                stringResource(R.string.chase_description),
                Modifier.padding(top = 8.dp).panel(),
                watching = watching,
                kidSkin = kidSkin
            )
        }
        if (banner != null && opening) {
            Text(
                banner,
                color = Kitchen.Shout,
                fontWeight = FontWeight.Bold,
                style = if (short) MaterialTheme.typography.labelLarge else MaterialTheme.typography.bodyLarge,
                modifier = Modifier.padding(top = 8.dp).panel().testTag("banner")
            )
        }
        if (tip != null && !over) {
            Row(
                Modifier.padding(top = 8.dp).fillMaxWidth().panel().testTag("power_tip"),
                verticalAlignment = Alignment.CenterVertically
            ) {
                PowerIcon(sprites[tip.name.lowercase()])
                Text(
                    stringResource(tip.explanation),
                    color = Kitchen.Ink,
                    fontWeight = FontWeight.Bold,
                    style = if (short) MaterialTheme.typography.labelLarge else MaterialTheme.typography.bodyLarge
                )
            }
        }
        if (over) {
            Text(
                stringResource(R.string.caught),
                style = MaterialTheme.typography.displayMedium,
                fontWeight = FontWeight.Black,
                color = Kitchen.Shout,
                textAlign = TextAlign.Center,
                modifier = Modifier.padding(top = 32.dp).fillMaxWidth().panel()
            )
        } else if (paused) {
            Text(
                stringResource(R.string.paused),
                style = MaterialTheme.typography.headlineMedium,
                fontWeight = FontWeight.Black,
                color = Kitchen.Ink,
                textAlign = TextAlign.Center,
                modifier = Modifier.padding(top = 32.dp).fillMaxWidth().panel().testTag("paused")
            )
        } else if (opening) {
            Text(
                stringResource(R.string.tap_to_jump),
                color = Kitchen.Muted,
                textAlign = TextAlign.Center,
                modifier = Modifier.padding(top = 32.dp).fillMaxWidth().panel()
            )
        }
    }
}

@Composable
private fun Score(world: () -> World, modifier: Modifier = Modifier) {
    val score = world.watch { it.score }
    val combo = world.watch { if (it.comboLive) minOf(it.combo, GameConfig.MAX_COMBO) else 0 }
    Row(modifier, verticalAlignment = Alignment.CenterVertically) {
        Text(
            formatScore(score),
            style = MaterialTheme.typography.displaySmall,
            fontWeight = FontWeight.Black,
            color = Kitchen.Ink,
            modifier = Modifier.testTag("score")
        )
        if (combo > 0) {
            Spacer(Modifier.width(10.dp))
            Text(
                "×$combo",
                style = MaterialTheme.typography.titleLarge,
                fontWeight = FontWeight.Black,
                color = Kitchen.Raised,
                modifier = Modifier
                    .background(Kitchen.Shout, RoundedCornerShape(12.dp))
                    .padding(horizontal = 10.dp, vertical = 2.dp)
                    .testTag("combo")
            )
        }
    }
}

@Composable
private fun Counts(world: () -> World, sprites: GameSprites, modifier: Modifier = Modifier) {
    val eaten = world.watch { it.eaten }
    val shield = world.watch { it.shield }
    val skates = world.watch { barLeft(it.skates, GameConfig.SKATES_TIME) }
    val tupper = world.watch { barLeft(it.tupper, GameConfig.TUPPER_TIME) }
    Column(modifier, horizontalAlignment = Alignment.End) {
        Text(
            pluralStringResource(R.plurals.croquetas_count, eaten, eaten),
            style = MaterialTheme.typography.titleMedium,
            fontWeight = FontWeight.Bold,
            color = Kitchen.Muted
        )
        if (shield) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                PowerIcon(sprites["sandwich"])
                Text(
                    stringResource(R.string.pop_sandwich),
                    color = Kitchen.GreenText,
                    fontWeight = FontWeight.Bold,
                    modifier = Modifier.testTag("power")
                )
            }
        }
        if (skates > 0) {
            PowerTimer(
                stringResource(R.string.pop_skates),
                skates,
                "skates",
                sprites["skates"]
            )
        }
        if (tupper > 0) {
            PowerTimer(
                stringResource(R.string.pop_tupper),
                tupper,
                "tupper",
                sprites["tupper"]
            )
        }
    }
}

/** What is left of a power-up's bar, in as many steps as its width can show. */
private fun barLeft(seconds: Double, whole: Double): Float = ceil(seconds / whole * BAR_STEPS).toFloat() / BAR_STEPS

private const val BAR_STEPS = 72

/** What a power-up does, said the first time it is picked up. */
private val PowerKind.explanation: Int get() = when (this) {
    PowerKind.SANDWICH -> R.string.tip_sandwich
    PowerKind.SKATES -> R.string.tip_skates
    PowerKind.TUPPER -> R.string.tip_tupper
    PowerKind.REMOTE -> R.string.tip_remote
}

/** The power-up's own picture beside its name: which one it is without reading colours. */
@Composable
private fun PowerIcon(sprite: PixelSprite) = Canvas(Modifier.padding(end = 6.dp).size(20.dp)) {
    val pixel = min(size.width / sprite.width, size.height / sprite.height)
    sprite.draw(this, (size.width - sprite.width * pixel) / 2, (size.height + sprite.height * pixel) / 2, pixel)
}

/**
 * A timed power-up: its picture and name, and a bar that drains as the time runs out. The bar's
 * track is outlined, so how much is left reads by length, not only by the fill's colour.
 */
@Composable
private fun PowerTimer(name: String, left: Float, tag: String, sprite: PixelSprite) =
    Row(verticalAlignment = Alignment.CenterVertically) {
        PowerIcon(sprite)
        Column(horizontalAlignment = Alignment.End) {
            Text(
                name,
                color = Kitchen.GreenText,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.testTag("power_$tag")
            )
            val fraction = left.coerceIn(0f, 1f)
            Box(
                Modifier
                    .width(72.dp)
                    .height(8.dp)
                    .border(1.dp, Kitchen.Muted, RoundedCornerShape(4.dp))
                    .padding(1.5.dp)
                    .semantics { progressBarRangeInfo = ProgressBarRangeInfo(fraction, 0f..1f) }
                    .testTag("power_bar_$tag")
            ) {
                Box(
                    Modifier.fillMaxHeight().fillMaxWidth(fraction).background(Kitchen.Green, RoundedCornerShape(3.dp))
                )
            }
        }
    }

/** HUD text sits on a cream panel: in landscape the tiled wall reaches the top of the screen. */
@Composable
private fun Modifier.panel() = background(Kitchen.Raised.copy(alpha = 0.92f), RoundedCornerShape(20.dp))
    .padding(horizontal = 16.dp, vertical = 6.dp)
