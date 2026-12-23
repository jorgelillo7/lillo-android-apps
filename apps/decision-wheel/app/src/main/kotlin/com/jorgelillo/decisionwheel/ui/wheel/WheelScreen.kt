package com.jorgelillo.decisionwheel.ui.wheel

import android.text.format.DateUtils
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.Easing
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.slideInVertically
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.gestures.detectDragGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.TextAutoSize
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.DateRange
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarDuration
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.SnackbarResult
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.material3.minimumInteractiveComponentSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.input.pointer.util.VelocityTracker
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsPropertyKey
import androidx.compose.ui.semantics.SemanticsPropertyReceiver
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.jorgelillo.core.designsystem.ConfettiBurst
import com.jorgelillo.core.designsystem.LilloBigButton
import com.jorgelillo.core.designsystem.LilloColors
import com.jorgelillo.core.designsystem.LilloSecondaryButton
import com.jorgelillo.core.designsystem.LilloSheet
import com.jorgelillo.core.designsystem.R as CoreR
import com.jorgelillo.core.designsystem.isShortScreen
import com.jorgelillo.decisionwheel.R
import com.jorgelillo.decisionwheel.domain.AppState
import com.jorgelillo.decisionwheel.domain.DecisionEngine
import com.jorgelillo.decisionwheel.domain.Spin
import com.jorgelillo.decisionwheel.domain.Wheel
import com.jorgelillo.decisionwheel.ui.home.FavoriteButton
import com.jorgelillo.decisionwheel.ui.theme.WheelColors
import kotlin.math.abs
import kotlin.math.atan2
import kotlin.random.Random
import kotlinx.coroutines.Job
import kotlinx.coroutines.launch

private val FrictionEasing = Easing { Spin.easeOut(it) }
private const val FULL_TURN = 360f

/** The wheel's current angle, for tests to check the pointer and the result agree. */
internal val WheelDegrees = SemanticsPropertyKey<Float>("WheelDegrees")
private var SemanticsPropertyReceiver.wheelDegrees by WheelDegrees

@OptIn(ExperimentalMaterial3Api::class, ExperimentalLayoutApi::class)
@Composable
internal fun WheelScreen(
    wheel: Wheel,
    state: AppState,
    onBack: () -> Unit,
    onEdit: () -> Unit,
    onAccept: (String) -> Unit,
    onShare: (String) -> Unit,
    onClearHistory: () -> Unit,
    onTick: () -> Unit,
    onToggleFavorite: () -> Unit
) {
    val scope = rememberCoroutineScope()
    val haptics = LocalHapticFeedback.current
    val snackbar = remember { SnackbarHostState() }
    val savedText = stringResource(R.string.saved_to_history)
    val shareLabel = stringResource(R.string.result_share)

    var vetoed by rememberSaveable(wheel.id) { mutableStateOf(listOf<String>()) }
    var winner by rememberSaveable(wheel.id) { mutableStateOf<String?>(null) }

    // The slices the shown result was drawn from; saved so it outlives a trip to Edit or a rotation.
    var winnerSlices by rememberSaveable(wheel.id) { mutableStateOf<String?>(null) }
    var spinning by remember { mutableStateOf(false) }

    // The winner was taken out: spin once the wheel has been drawn without it.
    var spinWithout by remember { mutableStateOf<String?>(null) }
    var showHistory by rememberSaveable { mutableStateOf(false) }
    var celebration by remember { mutableStateOf<Int?>(null) }

    // The wheel's angle and a spin's landing outlive a rotation, so the wheel and its result agree.
    var restDegrees by rememberSaveable(wheel.id) { mutableFloatStateOf(0f) }
    var landingDegrees by rememberSaveable(wheel.id) { mutableStateOf<Float?>(null) }
    val rotation = remember(wheel.id) { Animatable(landingDegrees?.mod(FULL_TURN) ?: restDegrees) }

    val history = state.historyOf(wheel.id)
    val weights = DecisionEngine.weights(
        options = wheel.options,
        vetoed = vetoed.toSet(),
        history = history,
        nowEpochMillis = System.currentTimeMillis(),
        avoidRepeats = state.avoidRepeats,
        chances = wheel.chances
    )
    val segments = DecisionEngine.segments(weights)
    val recent = weights.filter { (option, weight) -> weight < (wheel.chances[option] ?: 1) }.keys
    val slices = segments.joinToString("\n") { "${it.option}\t${it.sweepFraction}" }
    val canSpin = segments.size >= 2 && !spinning
    val chipColors = segmentColors(wheel.options.size)
    val colorByOption = wheel.options.zip(chipColors).toMap()

    fun land() {
        val angle = rotation.value.mod(FULL_TURN)
        restDegrees = angle
        landingDegrees = null
        winner = DecisionEngine.segmentAtPointer(segments, angle.toDouble())?.option
        winnerSlices = slices
    }

    // A spin cut short by a configuration change: the wheel starts at its landing, show the result.
    LaunchedEffect(wheel.id) {
        if (landingDegrees != null) land()
    }

    // Options edited away, vetoes reset or history cleared move the slices under the pointer: the
    // result no longer matches the wheel, so it goes.
    LaunchedEffect(slices, winner, spinning) {
        if (!spinning && winner != null && winnerSlices != slices) winner = null
    }
    LaunchedEffect(wheel.options) {
        vetoed = vetoed.filter { it in wheel.options }
    }

    // The "saved" message, whose Share sends the result it was shown for: it goes with that result.
    var message by remember { mutableStateOf<Job?>(null) }

    fun spin(fling: Float? = null) {
        if (!canSpin) return
        message?.cancel()
        val plan = Spin.plan(rotation.value.toDouble(), Random.Default, fling)
        winner = null
        spinning = true
        landingDegrees = plan.targetDegrees.toFloat()
        scope.launch {
            var last = rotation.value.toDouble()
            var lastTickAt = 0L
            rotation.animateTo(plan.targetDegrees.toFloat(), tween(plan.durationMillis, easing = FrictionEasing)) {
                val now = value.toDouble()
                if (DecisionEngine.boundariesCrossed(segments, last, now) > 0) {
                    val t = System.nanoTime()
                    if (t - lastTickAt > 25_000_000) { // at most ~40 ticks per second
                        haptics.performHapticFeedback(HapticFeedbackType.SegmentTick)
                        if (state.soundOn) onTick()
                        lastTickAt = t
                    }
                }
                last = now
            }
            rotation.snapTo(rotation.value.mod(FULL_TURN))
            land()
            haptics.performHapticFeedback(HapticFeedbackType.Confirm)
            celebration = (celebration ?: 0) + 1
            spinning = false
        }
    }

    fun takeWinnerOut() {
        val decided = winner ?: return
        message?.cancel()
        winner = null
        vetoed = vetoed + decided
        spinWithout = decided
    }

    LaunchedEffect(slices, spinWithout) {
        val removed = spinWithout ?: return@LaunchedEffect
        if (segments.any { it.option == removed }) return@LaunchedEffect
        spinWithout = null
        val last = segments.singleOrNull()
        if (last == null) {
            spin()
        } else {
            // One left: nothing to spin for.
            winnerSlices = slices
            winner = last.option
        }
    }

    Scaffold(
        containerColor = MaterialTheme.colorScheme.background,
        snackbarHost = { SnackbarHost(snackbar) },
        topBar = {
            TopAppBar(
                title = {
                    // The name is the user's: it shrinks to fit, then ends in an ellipsis.
                    Text(
                        wheel.name,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                        autoSize = TextAutoSize.StepBased(minFontSize = 16.sp, maxFontSize = 22.sp)
                    )
                },
                navigationIcon = {
                    IconButton(onClick = onBack, modifier = Modifier.testTag("back")) {
                        Icon(
                            Icons.AutoMirrored.Filled.ArrowBack,
                            contentDescription = stringResource(CoreR.string.lillo_back)
                        )
                    }
                },
                actions = {
                    FavoriteButton(wheel, onToggleFavorite)
                    IconButton(
                        onClick = { showHistory = true },
                        enabled = !spinning,
                        modifier = Modifier.testTag("history")
                    ) {
                        Icon(Icons.Filled.DateRange, contentDescription = stringResource(R.string.action_history))
                    }
                    IconButton(onClick = onEdit, enabled = !spinning, modifier = Modifier.testTag("edit")) {
                        Icon(Icons.Filled.Edit, contentDescription = stringResource(R.string.action_edit))
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = Color.Transparent)
            )
        }
    ) { padding ->
        val short = isShortScreen()
        val scroll = rememberScrollState() // above the two layouts, so turning or folding keeps it
        val wheelBox = @Composable { sizing: Modifier ->
            // The wheel says the result aloud: it is always there, so TalkBack hears the change.
            val spoken = winner?.let { stringResource(R.string.result_title) + " " + it }
            Box(
                modifier = sizing
                    .semantics {
                        liveRegion = LiveRegionMode.Polite
                        if (spoken != null) contentDescription = spoken
                    }
                    .pointerInput(segments, spinning) {
                        if (spinning) return@pointerInput
                        val tracker = VelocityTracker()
                        var previousAngle = 0f
                        detectDragGestures(
                            onDragStart = { start ->
                                winner = null
                                tracker.resetTracking()
                                previousAngle = angleOf(start, size.width / 2f, size.height / 2f)
                            },
                            onDrag = { change, _ ->
                                tracker.addPosition(change.uptimeMillis, change.position)
                                val angle = angleOf(change.position, size.width / 2f, size.height / 2f)
                                var delta = angle - previousAngle
                                if (delta > 180f) delta -= 360f
                                if (delta < -180f) delta += 360f
                                previousAngle = angle
                                if (delta > 0f) scope.launch { rotation.snapTo(rotation.value + delta) }
                            },
                            onDragEnd = {
                                val velocity = tracker.calculateVelocity()
                                val speed = abs(velocity.x) + abs(velocity.y)
                                if (speed >
                                    400f
                                ) {
                                    spin(fling = speed * 2f)
                                } else {
                                    restDegrees = rotation.value.mod(FULL_TURN)
                                }
                            }
                        )
                    },
                contentAlignment = Alignment.Center
            ) {
                val unknown = MaterialTheme.colorScheme.onSurfaceVariant
                WheelCanvas(segments, {
                    colorByOption[it] ?: unknown
                }, { rotation.value }, winner, Modifier.fillMaxSize().semantics { wheelDegrees = rotation.value })
                ConfettiBurst(celebration, WheelColors.Segments, Modifier.fillMaxSize())
            }
        }
        val controls: @Composable ColumnScope.() -> Unit = {
            Spacer(Modifier.height(12.dp))

            AnimatedVisibility(visible = winner == null) {
                LilloBigButton(
                    text = stringResource(if (spinning) R.string.spinning else R.string.spin),
                    onClick = { spin() },
                    enabled = canSpin,
                    modifier = Modifier.widthIn(max = 420.dp).testTag("spin")
                )
            }

            AnimatedVisibility(
                visible = winner != null,
                enter = fadeIn() + scaleIn(initialScale = 0.85f) + slideInVertically { it / 3 },
                exit = fadeOut()
            ) {
                ResultCard(
                    winner = winner.orEmpty(),
                    // The card can still be tapped while it fades: with no winner there is nothing to do.
                    onAccept = accept@{
                        val decided = winner ?: return@accept
                        onAccept(decided)
                        winner = null
                        message?.cancel()
                        message = scope.launch {
                            val answer = snackbar.showSnackbar(savedText, shareLabel, duration = SnackbarDuration.Long)
                            if (answer == SnackbarResult.ActionPerformed) onShare(decided)
                        }
                    },
                    onAgain = { spin() }.takeIf { canSpin },
                    onRemove = ::takeWinnerOut.takeIf { canSpin }
                )
            }

            Spacer(Modifier.height(20.dp))

            Text(
                text = stringResource(if (segments.size < 2) R.string.need_two else R.string.veto_hint),
                style = MaterialTheme.typography.labelLarge,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
            Spacer(Modifier.height(10.dp))
            FlowRow(
                horizontalArrangement = Arrangement.spacedBy(8.dp, Alignment.CenterHorizontally),
                verticalArrangement = Arrangement.spacedBy(8.dp),
                modifier = Modifier.fillMaxWidth()
            ) {
                wheel.options.forEachIndexed { i, option ->
                    val isVetoed = option in vetoed
                    val isRecent = !isVetoed && option in recent
                    OptionChip(
                        label = option,
                        color = chipColors[i],
                        vetoed = isVetoed,
                        recent = isRecent,
                        enabled = !spinning,
                        onClick = {
                            winner = null
                            vetoed = if (isVetoed) vetoed - option else vetoed + option
                        }
                    )
                }
            }
            if (vetoed.isNotEmpty()) {
                TextButton(
                    onClick = {
                        winner = null
                        vetoed = emptyList()
                    },
                    enabled = !spinning,
                    modifier = Modifier.testTag("veto_reset")
                ) { Text(stringResource(R.string.veto_reset)) }
            }
            if (recent.any { it in weights }) {
                Spacer(Modifier.height(6.dp))
                Text(
                    stringResource(R.string.recent_hint),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    textAlign = TextAlign.Center
                )
            }
            Spacer(Modifier.height(24.dp))
        }
        if (short) {
            // Landscape phones and handhelds: the wheel fills the height, the controls go beside it.
            Row(
                modifier = Modifier.fillMaxSize().padding(padding).padding(horizontal = 20.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                wheelBox(Modifier.fillMaxHeight().padding(vertical = 8.dp).aspectRatio(1f))
                Spacer(Modifier.width(24.dp))
                Column(
                    modifier = Modifier.weight(1f).fillMaxHeight().verticalScroll(scroll),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.Center
                ) { controls() }
            }
        } else {
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(padding)
                    .verticalScroll(scroll)
                    .padding(horizontal = 20.dp),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                wheelBox(Modifier.widthIn(max = 420.dp).fillMaxWidth().aspectRatio(1f))
                controls()
            }
        }
    }

    if (showHistory) {
        HistorySheet(
            entries = history.map { it.option to it.atEpochMillis },
            onClear = {
                onClearHistory()
                showHistory = false
            },
            onDismiss = { showHistory = false }
        )
    }
}

private fun angleOf(point: Offset, cx: Float, cy: Float): Float = Math.toDegrees(
    atan2(
        (point.y - cy).toDouble(),
        (
            point.x -
                cx
            ).toDouble()
    )
).toFloat()

@Composable
internal fun ResultCard(
    winner: String,
    onAccept: () -> Unit,
    /** Null when there is nothing left to spin for. */
    onAgain: (() -> Unit)?,
    onRemove: (() -> Unit)?
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(MaterialTheme.shapes.large)
            .background(MaterialTheme.colorScheme.surfaceContainer)
            .border(1.dp, LilloColors.current.brand.copy(alpha = 0.5f), MaterialTheme.shapes.large)
            .padding(20.dp),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Text(
            stringResource(R.string.result_title),
            color = LilloColors.current.accentText,
            style = MaterialTheme.typography.labelLarge
        )
        Text(
            winner,
            style = MaterialTheme.typography.displaySmall,
            fontWeight = FontWeight.Black,
            textAlign = TextAlign.Center,
            modifier = Modifier.padding(vertical = 8.dp).testTag("result")
        )
        LilloBigButton(
            stringResource(R.string.result_accept),
            onClick = onAccept,
            modifier = Modifier.testTag("accept")
        )
        if (onAgain != null) {
            Spacer(Modifier.height(8.dp))
            LilloSecondaryButton(
                stringResource(R.string.result_again),
                onClick = onAgain,
                modifier = Modifier.testTag("again")
            )
        }
        if (onRemove != null) {
            TextButton(onClick = onRemove, modifier = Modifier.padding(top = 4.dp).testTag("remove_again")) {
                Text(stringResource(R.string.result_remove), textAlign = TextAlign.Center)
            }
        }
    }
}

@Composable
private fun OptionChip(
    label: String,
    color: Color,
    vetoed: Boolean,
    recent: Boolean,
    enabled: Boolean,
    onClick: () -> Unit
) {
    val leftOut = stringResource(R.string.option_left_out)
    val spoken = if (recent) stringResource(R.string.option_recent, label) else label
    Row(
        modifier = Modifier
            .minimumInteractiveComponentSize() // 48 dp to tap, whatever the chip's drawn height
            .clip(CircleShape)
            .background(if (vetoed) Color.Transparent else color.copy(alpha = 0.18f))
            .border(
                1.dp,
                if (vetoed) MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.4f) else color.copy(alpha = 0.7f),
                CircleShape
            )
            .toggleable(value = !vetoed, enabled = enabled, role = Role.Checkbox, onValueChange = { onClick() })
            .semantics { if (vetoed) stateDescription = leftOut }
            .padding(horizontal = 12.dp, vertical = 7.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Box(
            Modifier.size(
                8.dp
            ).clip(
                CircleShape
            ).background(if (vetoed) MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.4f) else color)
        )
        Spacer(Modifier.size(6.dp))
        Text(
            text = if (recent) "$label ⏱" else label,
            color = if (vetoed) MaterialTheme.colorScheme.onSurfaceVariant else MaterialTheme.colorScheme.onSurface,
            textDecoration = if (vetoed) TextDecoration.LineThrough else null,
            style = MaterialTheme.typography.labelLarge,
            modifier = if (recent) Modifier.semantics { contentDescription = spoken } else Modifier
        )
    }
}

@Composable
private fun HistorySheet(entries: List<Pair<String, Long>>, onClear: () -> Unit, onDismiss: () -> Unit) {
    LilloSheet(onDismiss, MaterialTheme.colorScheme.surfaceContainer, verticalArrangement = Arrangement.Top) {
        Text(stringResource(R.string.history_title), style = MaterialTheme.typography.titleLarge)
        Spacer(Modifier.height(12.dp))
        if (entries.isEmpty()) {
            Text(stringResource(R.string.history_empty), color = MaterialTheme.colorScheme.onSurfaceVariant)
        } else {
            entries.forEach { (option, at) ->
                Row(Modifier.fillMaxWidth().padding(vertical = 10.dp)) {
                    Text(option, Modifier.weight(1f), fontWeight = FontWeight.SemiBold)
                    Text(
                        if (System.currentTimeMillis() - at < DateUtils.MINUTE_IN_MILLIS) {
                            stringResource(R.string.history_just_now)
                        } else {
                            DateUtils.getRelativeTimeSpanString(at).toString()
                        },
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
            }
            TextButton(onClick = onClear, modifier = Modifier.testTag("history_clear")) {
                Text(stringResource(R.string.history_clear))
            }
        }
    }
}
