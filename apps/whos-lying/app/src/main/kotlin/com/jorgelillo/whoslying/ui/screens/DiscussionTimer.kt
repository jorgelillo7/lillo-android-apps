package com.jorgelillo.whoslying.ui.screens

import android.media.AudioManager
import android.media.ToneGenerator
import android.os.Handler
import android.os.Looper
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.Stable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.listSaver
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import kotlinx.coroutines.delay

/** The discussion countdown, whatever draws it: seconds left, paused or not. */
@Stable
internal class DiscussionTimer(seconds: Int, left: Int = seconds, paused: Boolean = false) {
    /** The whole of it: what it started with, or more once extended past that. */
    var seconds by mutableIntStateOf(seconds)
        private set
    var left by mutableIntStateOf(left)
        internal set
    var paused by mutableStateOf(paused)
        private set

    val isUp: Boolean get() = left == 0

    /** Share of the time still left, 1 at the start and 0 when it is up. */
    val fraction: Float get() = left.toFloat() / seconds

    /** "m:ss". */
    val clock: String get() = "%d:%02d".format(left / 60, left % 60)

    /** A tap pauses or resumes it; once the time is up it stays up. */
    fun toggle() {
        if (!isUp) paused = !paused
    }

    /** A minute more, while there is still time. */
    fun extend() {
        if (isUp) return
        left += EXTRA_SECONDS
        seconds = maxOf(seconds, left)
    }

    companion object {
        const val EXTRA_SECONDS = 60

        /** With this many seconds left it ticks, so the last clues can hurry. */
        const val WARNING_SECONDS = 10

        val Saver = listSaver<DiscussionTimer, Int>(
            save = { listOf(it.seconds, it.left, if (it.paused) 1 else 0) },
            restore = { DiscussionTimer(it[0], it[1], it[2] == 1) }
        )
    }
}

/**
 * A [DiscussionTimer] of [seconds] that counts while it is shown and not paused: a short beep near the
 * end ([DiscussionTimer.WARNING_SECONDS]) and at zero a long one, when it
 * calls [onTimeUp] once. Survives rotation.
 */
@Composable
internal fun rememberDiscussionTimer(seconds: Int, onTimeUp: () -> Unit): DiscussionTimer {
    val timer = rememberSaveable(saver = DiscussionTimer.Saver) { DiscussionTimer(seconds) }
    val timeUp by rememberUpdatedState(onTimeUp)
    LaunchedEffect(timer.paused) {
        while (!timer.paused && timer.left > 0) {
            delay(1_000)
            timer.left--
            if (timer.left == DiscussionTimer.WARNING_SECONDS) beep(ToneGenerator.TONE_PROP_BEEP, 200)
            if (timer.isUp) {
                beep()
                timeUp()
            }
        }
    }
    return timer
}

/**
 * The clock of one round of discussion, or null with no time set ([seconds] 0): a new one, full, for each
 * number of players left. Call it above any choice of layout: saved state belongs to its place in the
 * code, so a clock inside a branch for landscape starts again when the phone is turned.
 */
@Composable
internal fun rememberRoundTimer(seconds: Int, playersLeft: Int, onTimeUp: () -> Unit): DiscussionTimer? =
    if (seconds > 0) key(playersLeft) { rememberDiscussionTimer(seconds, onTimeUp) } else null

internal fun beep(sound: Int = ToneGenerator.TONE_PROP_BEEP2, millis: Int = 600) {
    val tone = runCatching { ToneGenerator(AudioManager.STREAM_NOTIFICATION, ToneGenerator.MAX_VOLUME) }.getOrNull()
        ?: return
    if (runCatching { tone.startTone(sound, millis) }.isFailure) {
        tone.release()
        return
    }
    Handler(Looper.getMainLooper()).postDelayed({ tone.release() }, 1_000)
}
