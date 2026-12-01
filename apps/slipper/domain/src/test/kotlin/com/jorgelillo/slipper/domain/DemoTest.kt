package com.jorgelillo.slipper.domain

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/** The store screenshots' runs: clean at every stop, the same every time, and over soon after. */
class DemoTest {
    private val seeds = listOf(Demo.SEED, Daily.seed(Demo.DAILY_DAY))

    /** The run on autopilot: the world at each stop, and the last one. */
    private fun play(seed: Long): Pair<List<World>, World> {
        var w = Engine.start(seed)
        val atStops = mutableListOf<World>()
        val stops = Demo.STOPS.toMutableList()
        while (!w.over && w.time < Demo.PILOT_UNTIL + 60) {
            val next = Engine.step(w, Demo.input(w))
            if (next.time < Demo.PILOT_UNTIL) {
                val bad = next.events.filter {
                    it.at > w.time &&
                        (it.kind == EventKind.HIT || it.kind == EventKind.STUMBLE)
                }
                assertTrue(bad.isEmpty(), "seed $seed: ${bad.firstOrNull()?.kind} at ${next.time}")
            }
            w = next
            if (stops.isNotEmpty() && w.time >= stops.first()) {
                stops.removeAt(0)
                atStops += w
            }
        }
        return atStops to w
    }

    @Test
    fun theDemoRunsAreCleanAtEveryStop() {
        for (seed in seeds) {
            val (atStops, _) = play(seed)
            assertEquals(Demo.STOPS.size, atStops.size)
            for (w in atStops) {
                assertEquals(0.0, w.kid.stumble, "seed $seed at ${w.time}")
                assertTrue(w.eaten > 0, "seed $seed at ${w.time}: croquetas eaten by then")
            }
        }
    }

    @Test
    fun theDemoRunsEndSoonAfterThePilotLetsGo() {
        for (seed in seeds) assertTrue(play(seed).second.over, "seed $seed is caught")
    }

    @Test
    fun theDemoIsTheSameEveryTime() {
        for (seed in seeds) assertEquals(play(seed).first, play(seed).first)
    }
}
