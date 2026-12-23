package com.jorgelillo.slipper.domain

import kotlin.random.Random

/** What a run left behind, all that is kept or rewarded of it. */
data class RunFacts(
    val score: Int = 0,
    val eaten: Int = 0,
    val golden: Int = 0,
    val nearMisses: Int = 0,
    val seconds: Double = 0.0,
    /** Rooms gone through, the first kitchen as 0: 2 is the living room, 3 the kitchen again. */
    val rooms: Int = 0
) {
    companion object {
        fun of(w: World) = RunFacts(
            score = w.score,
            eaten = w.eaten,
            golden = w.golden,
            nearMisses = w.nearMisses,
            seconds = w.time,
            rooms = (w.chunks.lastOrNull { it.start <= w.distance }?.index ?: 0) / House.CHUNKS_PER_ROOM
        )
    }
}

/**
 * Something grandma asks for in a single run, with how much of it she may ask: from what an
 * ordinary run gives to what a good one does.
 */
enum class ErrandKind(val amounts: List<Int>, private val did: (RunFacts) -> Number) {
    EAT(listOf(15, 25, 35), RunFacts::eaten),
    CLOSE_ONES(listOf(2, 3), RunFacts::nearMisses),
    SCORE(listOf(600, 1000, 1400), RunFacts::score),
    LAST(listOf(20, 25, 30), RunFacts::seconds),
    ROOMS(listOf(2, 3), RunFacts::rooms);

    fun done(amount: Int, run: RunFacts): Boolean = did(run).toDouble() >= amount
}

data class Errand(val kind: ErrandKind, val amount: Int) {
    fun done(run: RunFacts): Boolean = kind.done(amount, run)
}

/** Grandma's errands: three a day, the same for everyone, each worth a golden croqueta the first time it is done. */
object Errands {
    const val A_DAY = 3
    private const val SALT = 7_340_033L

    /** Three different kinds, from the day alone. */
    fun of(epochDay: Long): List<Errand> {
        val rng = Random(epochDay * SALT)
        return ErrandKind.entries.shuffled(rng).take(A_DAY).map { Errand(it, it.amounts.random(rng)) }
    }

    /** Which of [epochDay]'s errands (by position) [run] does, beyond those [already] done. */
    fun newlyDone(epochDay: Long, run: RunFacts, already: Set<Int>): Set<Int> =
        of(epochDay).indices.filter { it !in already && of(epochDay)[it].done(run) }.toSet()
}
