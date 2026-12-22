package com.jorgelillo.tournaments.domain

import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

/** A player who leaves a Swiss halfway, and one who comes back. */
class LeavingTest {
    private fun swiss(n: Int, rounds: Int = Swiss.recommendedRounds(n), topCut: Int = 0, seed: Int = 1) =
        Tournaments.create(
            "t",
            "League",
            0,
            (1..n).map { "P$it" },
            Format.SWISS,
            swissRounds = rounds,
            topCut = topCut,
            random = Random(seed)
        )

    /** Plays every pending match: the player with the lower id wins 2-0. */
    private fun playRound(t: Tournament): Tournament = Tournaments.pending(t).fold(t) { acc, m ->
        if (m.a!! < m.b!!) Tournaments.record(acc, m, 2, 0) else Tournaments.record(acc, m, 0, 2)
    }

    private fun playOut(start: Tournament, seed: Int = 1): Tournament {
        var t = playRound(start)
        while (Tournaments.canPairNextRound(t)) t = playRound(Tournaments.pairNextRound(t, Random(seed)))
        return t
    }

    private fun meetings(t: Tournament) = t.matches.filter { it.a != null && it.b != null }.map { setOf(it.a, it.b) }

    @Test
    fun whoLeavesIsNotPairedAgainAndKeepsWhatTheyDid() {
        val afterOne = playRound(swiss(8))
        val points = Standings.of(afterOne).single { it.player == 1 }.points
        val left = Tournaments.drop(afterOne, 1)
        assertEquals(afterOne.revision + 1, left.revision)
        val end = playOut(left)
        assertTrue(end.matches.none { it.round > 1 && it.involves(1) })
        assertEquals(points, Standings.of(end).single { it.player == 1 }.points)
        assertEquals(8, Standings.of(end).size, "still in the table")
        assertTrue(end.isOver)
        assertEquals(2, end.champion)
        // Seven left: one bye a round, never the same player.
        val byes = end.matches.filter { it.isBye }.map { it.a }
        assertEquals(end.swissRounds - 1, byes.size)
        assertEquals(byes.size, byes.toSet().size)
    }

    /** In a league whoever was to meet the one who left has the bye: nobody meets twice, whenever it happens. */
    @Test
    fun aLeagueGoesOnWithoutARematch() {
        for (n in 4..9) {
            for (after in 1 until Swiss.maxRounds(n) - 1) {
                for (seed in 1..4) {
                    var t = playRound(swiss(n, Swiss.maxRounds(n), seed = seed))
                    repeat(after - 1) { t = playRound(Tournaments.pairNextRound(t, Random(seed))) }
                    val gone = Random(seed).nextInt(n) + 1
                    val met = meetings(t).filter { gone in it }.size
                    t = playOut(Tournaments.drop(t, gone), seed)
                    val all = meetings(t)
                    val case = "n=$n after=$after seed=$seed"
                    assertEquals(all.size, all.toSet().size, "rematch $case")
                    assertEquals((n - 1) * (n - 2) / 2 + met, all.size, "everyone still there met everyone, $case")
                    assertTrue(t.isOver, case)
                }
            }
        }
    }

    @Test
    fun whoComesBackIsPairedAgain() {
        var t = Tournaments.drop(playRound(swiss(6, rounds = 3)), 2)
        t = playRound(Tournaments.pairNextRound(t, Random(1)))
        assertTrue(t.round(Stage.SWISS, 2).none { it.involves(2) })
        t = Tournaments.pairNextRound(Tournaments.comeBack(t, 2), Random(1))
        assertTrue(t.round(Stage.SWISS, 3).any { it.involves(2) })
    }

    @Test
    fun leavingIsOnlyOfferedWhileItChangesSomething() {
        val fresh = swiss(4)
        assertFalse(Tournaments.canDrop(fresh, 1), "before any result, draw again without them")
        val one = playRound(fresh)
        assertTrue(Tournaments.canDrop(one, 1))
        val last = Tournaments.pairNextRound(one, Random(1))
        assertFalse(Tournaments.canDrop(last, 1), "no round left to pair")
        assertEquals(last, Tournaments.drop(last, 1))
        val three = Tournaments.drop(one, 1)
        val two = Tournaments.drop(three, 2)
        assertFalse(Tournaments.canDrop(two, 3), "two have to stay")
        assertFalse(Tournaments.canDrop(three, 1), "gone already")
        val cup = Tournaments.create("k", "K", 0, listOf("A", "B", "C"), Format.ELIMINATION, random = Random(1))
        assertFalse(Tournaments.canDrop(playRound(cup), 1), "a knockout has no next round to skip")
    }

    /** With a top cut to come, someone can still leave (or come back) until the bracket is drawn. */
    @Test
    fun betweenTheLastRoundAndTheCutTheNextOneTakesThePlace() {
        val end = playOut(swiss(8, topCut = 4))
        val table = Standings.of(end).map { it.player }
        assertEquals(table.take(4), Swiss.topCut(end, 4))
        assertEquals(3, Swiss.cutRow(end, Standings.of(end)))

        val left = Tournaments.drop(end, table[1])
        assertEquals(listOf(table[0], table[2], table[3], table[4]), Swiss.topCut(left, 4))
        assertEquals(4, Swiss.cutRow(left, Standings.of(left)), "the line goes under the fifth")
        assertEquals(table.take(4), Swiss.topCut(Tournaments.comeBack(left, table[1]), 4))

        val cut = Tournaments.startTopCut(left)
        assertEquals(Swiss.topCut(left, 4).toSet(), Swiss.throughCut(cut))
        assertFalse(Tournaments.canDrop(cut, table[0]), "the bracket is drawn")
        assertFalse(Tournaments.canReturn(cut, table[1]))
    }

    @Test
    fun theCutsLineIsOnlyThereWhenSomeoneIsLeftOut() {
        val noCut = playRound(swiss(6))
        assertEquals(-1, Swiss.cutRow(noCut, Standings.of(noCut)))
        val worst = playRound(swiss(5, topCut = 4)).let { t -> Tournaments.drop(t, Standings.of(t)[0].player) }
        assertEquals(-1, Swiss.cutRow(worst, Standings.of(worst)), "the last one goes through too")
    }

    /**
     * Pairing with someone gone repeats a match only when no pairing of those left avoids it,
     * whoever has the bye.
     */
    @Test
    fun withSomeoneGoneARematchIsTheLastResort() {
        for (n in 4..8) {
            for (gone in 1..n - 3) {
                for (seed in 1..40) {
                    val random = Random(seed * 100 + n * 10 + gone)
                    var t = swiss(n, rounds = maxOf(2, Swiss.recommendedRounds(n)), seed = seed)
                    t = Tournaments.pending(t).fold(t) { acc, m ->
                        if (random.nextBoolean()) Tournaments.record(acc, m, 2, 0) else Tournaments.record(acc, m, 0, 2)
                    }
                    (1..n).shuffled(random).take(gone).forEach { t = Tournaments.drop(t, it) }
                    while (Tournaments.canPairNextRound(t)) {
                        val met = meetings(t).toSet()
                        val here = t.players.map { it.id } - t.dropped.toSet()
                        t = Tournaments.pairNextRound(t, random)
                        val round = t.round(Stage.SWISS, Tournaments.currentSwissRound(t))
                        val repeats = round.any { !it.isBye && setOf(it.a, it.b) in met }
                        val case = "n=$n gone=$gone seed=$seed"
                        assertEquals(here.toSet(), round.flatMap { listOfNotNull(it.a, it.b) }.toSet(), case)
                        if (repeats) assertFalse(avoidable(here, met), "a rematch that could be avoided, $case")
                        t = playRound(t)
                    }
                }
            }
        }
    }

    /** Whether some pairing of [left], one of them with the bye when they are odd, repeats nothing in [met]. */
    private fun avoidable(left: List<Int>, met: Set<Set<Int?>>): Boolean = when {
        left.isEmpty() -> true

        left.size % 2 == 1 -> left.any { avoidable(left - it, met) }

        else -> left.drop(1).any { other ->
            setOf<Int?>(left.first(), other) !in met && avoidable(left - left.first() - other, met)
        }
    }

    @Test
    fun whoLeavesALeagueInTheLeadCanStillWinIt() {
        var t = swiss(4, rounds = Swiss.maxRounds(4))
        // Player 1 wins two rounds and leaves; everything else is drawn.
        repeat(2) { round ->
            if (round > 0) t = Tournaments.pairNextRound(t, Random(1))
            t = Tournaments.pending(t).fold(t) { acc, m ->
                when (1) {
                    m.a -> Tournaments.record(acc, m, 2, 0)
                    m.b -> Tournaments.record(acc, m, 0, 2)
                    else -> Tournaments.record(acc, m, 1, 1, draw = true)
                }
            }
        }
        t = Tournaments.pairNextRound(Tournaments.drop(t, 1), Random(1))
        t = Tournaments.pending(t).fold(t) { acc, m -> Tournaments.record(acc, m, 1, 1, draw = true) }
        assertTrue(t.isOver)
        assertEquals(1, t.champion)
    }

    @Test
    fun theTopCutTakesWhoeverIsStillThere() {
        val end = playOut(Tournaments.drop(playRound(swiss(8, topCut = 4)), 1))
        val seeds = Swiss.topCut(end, 4)
        assertFalse(1 in seeds)
        assertEquals(4, seeds.size)
        assertTrue(Share.isWellFormed(Tournaments.startTopCut(end)))
        var few = playRound(swiss(5, topCut = 4))
        for (p in 1..3) few = Tournaments.drop(few, p)
        assertEquals(4, Swiss.topCut(playOut(few), 4).size, "with too few left, the cut is still whole")
    }

    @Test
    fun aNewDrawBringsEveryoneBack() {
        val one = playRound(swiss(4))
        val cleared = Tournaments.drop(one, 1).let { t -> t.matches.fold(t) { acc, m -> Tournaments.clear(acc, m) } }
        val again = Tournaments.draw(cleared, Random(3))
        assertTrue(again.dropped.isEmpty())
        assertTrue(again.round(Stage.SWISS, 1).any { it.involves(1) })
    }

    @Test
    fun whoLeftTravelsInTheLinkAndCostsNothingOtherwise() {
        val t = playRound(swiss(6))
        val left = Tournaments.drop(t, 3)
        assertEquals(left, Share.decode(Share.encode(left)))
        assertEquals(Share.encode(t.copy(revision = left.revision)).length, Share.encode(t).length)
        assertTrue(Share.encode(left).length > Share.encode(t).length)
    }
}
