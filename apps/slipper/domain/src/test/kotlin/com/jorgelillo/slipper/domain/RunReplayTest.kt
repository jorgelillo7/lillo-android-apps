package com.jorgelillo.slipper.domain

import com.jorgelillo.slipper.domain.GameConfig as C
import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals

/**
 * A challenge link replays the friend's run, so a seed and the same taps must give the same run in
 * every release. Each run here is played by a fixed bot and every step of it, every field of the
 * world, goes into one number. If a number moves, the runs changed: bump [GameConfig.VERSION] and
 * record it again; a change meant only to be faster must leave them all alone.
 */
class RunReplayTest {
    private class Played(val steps: Int, val last: World, val fingerprint: Long)

    private fun play(seed: Long, lesson: Boolean = false): Played {
        val taps = Random(seed)
        var holdUntil = 0.0
        var w = Engine.start(seed, lesson)
        var fingerprint = w.toString().hashCode().toLong()
        var steps = 0
        while (!w.over && steps < MAX_STEPS) {
            val ahead = w.furniture.any { !it.bumped && it.x - (w.distance + C.KID_W) in 0.0..9.0 }
            val lowSoon = w.slippers.any { !it.passed && it.kind == SlipperKind.LOW && w.distance - it.x in 0.0..9.0 }
            val tap = w.kid.standing && (ahead || lowSoon) && taps.nextDouble() < 0.6
            if (tap) holdUntil = w.time + C.MAX_HOLD * taps.nextDouble()
            w = Engine.step(w, Input(tapped = tap, holding = w.time < holdUntil))
            fingerprint = fingerprint * 31 + w.toString().hashCode()
            steps++
        }
        return Played(steps, w, fingerprint)
    }

    private fun summary(p: Played) = "${p.steps} steps, ${p.last.score} points, ${p.last.eaten} eaten, ${p.fingerprint}"

    @Test
    fun aSeedAndTheSameTapsGiveTheSameRunAsTheReleasedGame() {
        assertEquals(RECORDED, RECORDED.mapValues { (seed, _) -> summary(play(seed)) })
    }

    @Test
    fun theLessonRunIsTheSameAsTheReleasedGames() {
        assertEquals(
            "3235 steps, 1071 points, 23 eaten, 5434770386728228624",
            summary(play(seed = 1, lesson = true))
        )
    }

    private companion object {
        const val MAX_STEPS = 120 * 90
        val RECORDED = mapOf(
            1L to "2350 steps, 760 points, 16 eaten, 742394470853553036",
            2L to "3446 steps, 1080 points, 30 eaten, 6090570410254867507",
            3L to "2994 steps, 1269 points, 28 eaten, 3758671890906587770",
            42L to "2618 steps, 732 points, 19 eaten, 25515269347949482",
            123_456_789L to "2316 steps, 713 points, 20 eaten, 446183213661968158",
            -7L to "2118 steps, 518 points, 15 eaten, -7292350006844170182",
            Daily.seed(20_000) to "2902 steps, 1082 points, 28 eaten, -7414803938840406665"
        )
    }
}
