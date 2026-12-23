package com.jorgelillo.tournaments.domain

import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

class BracketTest {

    /** Any number has a size, and finding it ends: past 2^30 there is no bigger power of two. */
    @Test(timeout = 5_000)
    fun anyNumberHasABracketSize() {
        val sizes = mapOf(
            Int.MIN_VALUE to 2,
            -1 to 2,
            0 to 2,
            (1 shl 29) + 1 to (1 shl 30),
            1 shl 30 to (1 shl 30),
            (1 shl 30) + 1 to (1 shl 30),
            Int.MAX_VALUE to (1 shl 30)
        )
        assertEquals(sizes, sizes.mapValues { Bracket.size(it.key) })
        assertEquals(30, Bracket.rounds(Int.MAX_VALUE))
    }

    private fun names(n: Int) = (1..n).map { "P$it" }

    private fun elimination(n: Int, seed: Int = 1) =
        Tournaments.create("t", "Cup", 20_000, names(n), Format.ELIMINATION, random = Random(seed))

    @Test
    fun sizesAndRounds() {
        assertEquals(listOf(2, 2, 4, 8, 8, 16, 16), listOf(1, 2, 3, 5, 8, 11, 16).map(Bracket::size))
        assertEquals(3, Bracket.rounds(6))
        assertEquals(4, Bracket.rounds(11))
    }

    /** A phone shows the knockout one round at a time, opening on the one being played. */
    @Test
    fun theRoundToShowIsTheOneBeingPlayed() {
        var t = Tournaments.create("t", "Cup", 0, listOf("A", "B", "C", "D"), Format.ELIMINATION, random = Random(1))
        assertEquals(1, Tournaments.currentEliminationRound(t))
        t.round(Stage.ELIMINATION, 1).forEach { t = Tournaments.record(t, it, 2, 0) }
        assertEquals(2, Tournaments.currentEliminationRound(t))
        t = Tournaments.record(t, t.round(Stage.ELIMINATION, 2).single(), 2, 0)
        assertEquals(2, Tournaments.currentEliminationRound(t))
        val league = Tournaments.create("l", "League", 0, listOf("A", "B", "C", "D"), Format.SWISS, random = Random(1))
        assertEquals(0, Tournaments.currentEliminationRound(league))
    }

    @Test
    fun standardSeedOrder() {
        assertEquals(listOf(1, 8, 4, 5, 2, 7, 3, 6), Bracket.seedOrder(8))
    }

    @Test
    fun everyPlayerOnceAndNoByeAgainstBye() {
        for (n in 2..33) {
            val t = elimination(n)
            val first = t.round(Stage.ELIMINATION, 1)
            assertEquals(Bracket.size(n) / 2, first.size, "n=$n")
            assertTrue(first.none { it.a == null && it.b == null }, "n=$n")
            assertEquals(t.players.map { it.id }.toSet(), first.flatMap { listOfNotNull(it.a, it.b) }.toSet())
            assertEquals(Bracket.size(n) - n, first.count { it.isBye })
            assertEquals(Bracket.size(n) - 1, t.matches.size)
        }
    }

    @Test
    fun sixPlayersByesGoStraightToSemis() {
        val t = elimination(6)
        val semis = t.round(Stage.ELIMINATION, 2)
        val byes = t.round(Stage.ELIMINATION, 1).filter { it.isBye }.map { it.a ?: it.b }
        assertEquals(2, byes.size)
        assertEquals(byes.toSet(), semis.flatMap { listOfNotNull(it.a, it.b) }.toSet())
        // The two players with a bye are on opposite halves, waiting for an opponent (not a bye).
        assertTrue(semis.all { (it.a == null) != (it.b == null) && !it.isBye && it.winner(3) == null })
    }

    @Test
    fun playingItOutCrownsAChampion() {
        var t = elimination(11)
        while (Tournaments.pending(t).isNotEmpty()) {
            t = Tournaments.record(t, Tournaments.pending(t).first(), 2, 1, "20 vidas a 0")
        }
        val final = t.round(Stage.ELIMINATION, 4).single()
        assertEquals(final.a, t.champion)
        assertTrue(t.isOver)
    }

    @Test
    fun changingAnEarlierResultClearsWhatFollowed() {
        var t = elimination(4)
        val (m0, m1) = t.round(Stage.ELIMINATION, 1)
        t = Tournaments.record(t, m0, 2, 0)
        t = Tournaments.record(t, m1, 2, 0)
        t = Tournaments.record(t, t.round(Stage.ELIMINATION, 2).single(), 2, 1, "close")
        assertEquals(m0.a, t.champion)

        t = Tournaments.record(t, t.round(Stage.ELIMINATION, 1)[0], 1, 2)
        val final = t.round(Stage.ELIMINATION, 2).single()
        assertEquals(m0.b, final.a)
        assertEquals(0, final.winsA + final.winsB)
        assertEquals("", final.comment)
        assertNull(t.champion)
    }

    /** Every change bumps the version, so the newest copy wins an import; the day and champion travel. */
    @Test
    fun everyChangeBumpsTheRevision() {
        var t = elimination(4)
        val created = t.revision
        t = Tournaments.record(t, t.round(Stage.ELIMINATION, 1)[0], 2, 0)
        assertEquals(created + 1, t.revision)
        t = Tournaments.clear(t, t.round(Stage.ELIMINATION, 1)[0])
        assertEquals(created + 2, t.revision)
        while (Tournaments.pending(t).isNotEmpty()) t = Tournaments.record(t, Tournaments.pending(t).first(), 2, 1)
        assertEquals(created + 5, t.revision)

        var league = Tournaments.create("s", "League", 20_000, names(4), Format.SWISS, random = Random(1))
        val before = league.revision
        Tournaments.pending(league).forEach { league = Tournaments.record(league, it, 2, 0) }
        league = Tournaments.pairNextRound(league, Random(1))
        assertEquals(before + 3, league.revision)

        val back = Share.decode(Share.encode(t))!!
        assertEquals(20_000L, back.epochDay)
        assertEquals(t.revision, back.revision)
        assertEquals(t.champion, back.champion)
    }

    @Test
    fun redrawOnlyBeforeResults() {
        val t = elimination(8)
        assertTrue(Tournaments.canRedraw(t))
        val redrawn = Tournaments.draw(t, Random(99))
        assertTrue(redrawn.matches != t.matches)
        val played = Tournaments.record(t, t.round(Stage.ELIMINATION, 1)[0], 1, 0)
        assertTrue(!Tournaments.canRedraw(played))
    }

    @Test
    fun aNewTournamentTrimsItsTextsAndFitsItsSwissSettings() {
        val cup = Tournaments.create("t", "  Cup  ", 0, listOf(" Ann ", "Bob  "), Format.ELIMINATION, game = " Magic ")
        assertEquals("Cup", cup.name)
        assertEquals("Magic", cup.game)
        assertEquals(listOf("Ann", "Bob"), cup.players.map { it.name })

        val four = Tournaments.create("s", "League", 0, names(4), Format.SWISS, swissRounds = 10, topCut = 4)
        assertEquals(3, four.swissRounds)
        assertEquals(0, four.topCut)
        val five = Tournaments.create("s", "League", 0, names(5), Format.SWISS, swissRounds = 10, topCut = 2)
        assertEquals(5, five.swissRounds)
        assertEquals(2, five.topCut)
    }

    @Test
    fun bestOfOneAndFive() {
        val bo1 = Tournaments.create("t", "Cup", 0, names(2), Format.ELIMINATION, bestOf = 1)
        assertEquals(bo1.matches.single().a, Tournaments.record(bo1, bo1.matches.single(), 1, 0).champion)
        val bo5 = Tournaments.create("t", "Cup", 0, names(2), Format.ELIMINATION, bestOf = 5)
        assertNull(Tournaments.record(bo5, bo5.matches.single(), 2, 1).champion)
        assertEquals(bo5.matches.single().b, Tournaments.record(bo5, bo5.matches.single(), 2, 3).champion)
    }

    /**
     * A second tap on "Pair round N", "Start top N", "Undo pairings" or "Redraw" lands after the
     * first one's change: it changes nothing instead of failing.
     */
    @Test
    fun aSecondTapOnAStepAlreadyTakenChangesNothing() {
        var swiss = Tournaments.create("s", "League", 0, names(8), Format.SWISS, topCut = 4, random = Random(1))
        swiss = Tournaments.pending(swiss).fold(swiss) { acc, m -> Tournaments.record(acc, m, 2, 0) }
        val paired = Tournaments.pairNextRound(swiss)
        assertEquals(paired, Tournaments.pairNextRound(paired))
        val unpaired = Tournaments.unpairLastRound(paired)
        assertEquals(unpaired, Tournaments.unpairLastRound(unpaired))
        var over = paired
        while (Tournaments.pending(over).isNotEmpty() || Tournaments.canPairNextRound(over)) {
            over = if (Tournaments.canPairNextRound(over)) {
                Tournaments.pairNextRound(over)
            } else {
                Tournaments.pending(over).fold(over) { acc, m -> Tournaments.record(acc, m, 2, 1) }
            }
        }
        val cut = Tournaments.startTopCut(over)
        assertTrue(cut.eliminationRounds > 0)
        assertEquals(cut, Tournaments.startTopCut(cut))
        val played = Tournaments.record(elimination(4), elimination(4).matches.first(), 2, 0)
        assertEquals(played, Tournaments.draw(played, Random(5)))
    }
}
