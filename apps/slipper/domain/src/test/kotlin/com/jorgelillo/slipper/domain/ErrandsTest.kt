package com.jorgelillo.slipper.domain

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/** Grandma's three errands a day: the same for everyone, reachable, and counted once. */
class ErrandsTest {
    /** Players compare them: a day's errands never change once the app that has them is out. */
    @Test
    fun aDaysErrandsAreFixed() {
        val week = (20_800L..20_806L).map { day ->
            Errands.of(day).joinToString { "${it.kind} ${it.amount}" }
        }
        println(
            "NOEAT " +
                (20_000L..20_020L).filter { d ->
                    listOf(d, d + 1).all { e ->
                        Errands.of(e).none {
                            it.kind ==
                                ErrandKind.EAT
                        }
                    }
                }
        )
        assertEquals(
            listOf(
                "LAST 20, CLOSE_ONES 2, SCORE 1000",
                "CLOSE_ONES 2, ROOMS 2, SCORE 1000",
                "ROOMS 3, SCORE 600, CLOSE_ONES 2",
                "LAST 20, EAT 15, CLOSE_ONES 3",
                "SCORE 1400, ROOMS 3, LAST 25",
                "ROOMS 2, SCORE 600, LAST 20",
                "SCORE 1000, ROOMS 3, CLOSE_ONES 2"
            ),
            week
        )
    }

    @Test
    fun threeDifferentKindsEveryDayAndEveryKindComesUp() {
        val days = (20_000L..20_400L).map(Errands::of)
        assertTrue(days.all { errands -> errands.map { it.kind }.toSet().size == Errands.A_DAY })
        assertTrue(days.flatten().all { it.amount in it.kind.amounts })
        assertEquals(ErrandKind.entries.toSet(), days.flatten().map { it.kind }.toSet())
    }

    @Test
    fun eachKindReadsItsOwnPartOfTheRun() {
        val facts = mapOf(
            ErrandKind.EAT to RunFacts(eaten = 25),
            ErrandKind.CLOSE_ONES to RunFacts(nearMisses = 25),
            ErrandKind.SCORE to RunFacts(score = 25),
            ErrandKind.LAST to RunFacts(seconds = 25.0),
            ErrandKind.ROOMS to RunFacts(rooms = 25)
        )
        for ((kind, run) in facts) {
            assertTrue(Errand(kind, 25).done(run), "$kind")
            assertEquals(false, Errand(kind, 26).done(run), "$kind")
            assertTrue(
                facts.filterKeys {
                    it != kind
                }.values.none { Errand(kind, 1).done(it) },
                "$kind reads only its own"
            )
        }
    }

    @Test
    fun anErrandDoneAlreadyIsNotDoneAgain() {
        val everything = RunFacts(score = 9_999, eaten = 99, nearMisses = 99, seconds = 99.0, rooms = 9)
        assertEquals(setOf(0, 1, 2), Errands.newlyDone(20_800, everything, emptySet()))
        assertEquals(setOf(0, 2), Errands.newlyDone(20_800, everything, setOf(1)))
        assertEquals(emptySet(), Errands.newlyDone(20_800, RunFacts(), emptySet()))
    }

    /** The facts come from the run itself, read at its end: the rooms are the ones he went through. */
    @Test
    fun theFactsOfARunAreWhatItCounted() {
        var w = Engine.start(3)
        while (w.distance < House.build(3, 0, 0.0).chunk.end) w = Engine.step(w, Input.NONE)
        assertEquals(RunFacts(w.score, w.eaten, w.golden, w.nearMisses, w.time, rooms = 0), RunFacts.of(w))
        val far = w.copy(distance = 1_000.0, chunks = listOf(Chunk(13, 950.0, 1_010.0, Room.LIVING_ROOM)))
        assertEquals(2, RunFacts.of(far).rooms)
    }
}
