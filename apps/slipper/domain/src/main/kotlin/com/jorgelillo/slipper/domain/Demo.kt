package com.jorgelillo.slipper.domain

import com.jorgelillo.slipper.domain.GameConfig as C

/**
 * Runs that look the same every time, for the store screenshots (a debug-only launch option): a
 * fixed seed and a fixed run of the day, played by [input] step by step, held still at each of
 * [STOPS] until the next tap, and let go at [PILOT_UNTIL] so she catches him and the result shows.
 * The engine is deterministic and [input] reads only the world, so each stop is the same picture.
 */
object Demo {
    /** Picked from thousands for a clean run with croquetas, slippers and near misses at the stops. */
    const val SEED = 36L
    const val DAILY_DAY = 20_600L

    /** Run times (s) the demo stands still at, for a screenshot. */
    val STOPS = listOf(4.0, 9.0)

    /** After this the autopilot lets go: no more jumps, and the run soon ends. */
    const val PILOT_UNTIL = 12.0

    /**
     * A careful player that never reads the screen: hops low slippers, furniture, toys and the cat
     * just in time, holds the jump for tall furniture, and stays down while a high slipper passes.
     */
    fun input(w: World): Input {
        if (w.time >= PILOT_UNTIL) return Input.NONE
        val speed = Engine.runSpeed(w.time) * if (w.skates > 0) C.SKATES_SPEED else 1.0
        val x = w.distance
        fun arrivesIn(s: Slipper) = (x - (s.x + C.SLIPPER_W)) / (s.speed - speed)
        val highSoon = w.slippers.any { !it.passed && it.kind == SlipperKind.HIGH && arrivesIn(it) in 0.0..0.45 }
        val lowSoon = w.slippers.any { !it.passed && it.kind == SlipperKind.LOW && arrivesIn(it) in 0.0..0.12 }
        val ahead = w.furniture.filter { !it.bumped }.map { it.x to it.top } +
            w.cats.filter { !it.fled }.map { it.x to C.CAT_H }
        val obstacle = ahead.any { (fx, _) -> fx - (x + C.KID_W) in 0.0..(speed * 0.22) }
        val tall = ahead.any { (fx, top) -> top >= TALL && fx - (x + C.KID_W) in -C.KID_W..(speed * 0.6) }
        val tap = (lowSoon || obstacle) && !highSoon && w.kid.standing
        return Input(tapped = tap, holding = tap || (!w.kid.standing && w.kid.vy > 0 && tall))
    }

    /** Furniture at least this tall needs a held jump. */
    private const val TALL = 7.0
}
