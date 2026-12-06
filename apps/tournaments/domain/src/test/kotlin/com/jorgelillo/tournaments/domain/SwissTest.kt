package com.jorgelillo.tournaments.domain

import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

class SwissTest {

    private fun swiss(n: Int, topCut: Int = 0, seed: Int = 1) = Tournaments.create(
        "t",
        "League",
        0,
        (1..n).map { "P$it" },
        Format.SWISS,
        topCut = topCut,
        random = Random(seed)
    )

    /** Plays every pending match: the player with the lower id wins 2-0. */
    private fun playRound(t: Tournament): Tournament = Tournaments.pending(t).fold(t) { acc, m ->
        if (m.a!! < m.b!!) Tournaments.record(acc, m, 2, 0) else Tournaments.record(acc, m, 0, 2)
    }

    @Test
    fun recommendedRounds() {
        assertEquals(listOf(1, 2, 3, 3, 4, 5), listOf(2, 4, 6, 8, 11, 32).map(Swiss::recommendedRounds))
    }

    @Test
    fun noRematchesAndOneByeEach() {
        for (n in 3..12) {
            for (seed in 1..5) {
                var t = swiss(n, seed = seed)
                while (true) {
                    t = playRound(t)
                    if (!Tournaments.canPairNextRound(t)) break
                    t = Tournaments.pairNextRound(t, Random(seed))
                }
                assertTrue(t.isSwissOver, "n=$n")
                val real = t.matches.filter { !it.isBye }.map { setOf(it.a, it.b) }
                assertEquals(real.size, real.toSet().size, "rematch n=$n seed=$seed")
                val byes = t.matches.filter { it.isBye }.map { it.a }
                assertEquals(byes.size, byes.toSet().size, "double bye n=$n seed=$seed")
                assertEquals(if (n % 2 == 1) t.swissRounds else 0, byes.size)
                assertEquals(t.players.size, Standings.of(t).size)
            }
        }
    }

    @Test
    fun byeCountsAsAWin() {
        val t = playRound(swiss(5))
        val byePlayer = t.round(Stage.SWISS, 1).single { it.isBye }.a
        val row = Standings.of(t).single { it.player == byePlayer }
        assertEquals(Standings.WIN, row.points)
    }

    @Test
    fun drawsAndTieBreakers() {
        var t = swiss(4, seed = 3)
        val (m0, m1) = t.round(Stage.SWISS, 1)
        t = Tournaments.record(t, m0, 1, 1, draw = true)
        t = Tournaments.record(t, m1, 2, 1)
        val table = Standings.of(t)
        assertEquals(m1.a, table.first().player)
        assertEquals(listOf(3, 1, 1, 0), table.map { it.points })
        assertTrue(table.first().gameWinRate > 0.6)
    }

    /**
     * Level on points, the opponents' match-win rate decides before the game-win rate, which
     * decides before the opponents' game-win rate; a winless opponent counts as one third.
     */
    @Test
    fun tieBreakersInOrderWithAOneThirdFloor() {
        fun m(round: Int, slot: Int, a: Int, b: Int, winsA: Int, winsB: Int) =
            Match(Stage.SWISS, round, slot, a, b, winsA, winsB)
        val t = Tournament(
            "t",
            "League",
            epochDay = 0,
            format = Format.SWISS,
            swissRounds = 2,
            players = (1..6).map { Player(it, "P$it") },
            matches = listOf(
                m(1, 0, 1, 2, 2, 1),
                m(1, 1, 3, 4, 2, 0),
                m(1, 2, 5, 6, 2, 0),
                m(2, 0, 3, 1, 2, 0),
                m(2, 1, 2, 6, 2, 0),
                m(2, 2, 4, 5, 2, 0)
            )
        )
        val table = Standings.of(t)
        fun row(p: Int) = table.single { it.player == p }
        fun place(p: Int) = table.indexOfFirst { it.player == p }

        // 1, 2, 4 and 5 all have 3 points (one win, one loss).
        assertEquals(setOf(3), listOf(1, 2, 4, 5).map { row(it).points }.toSet())
        // Player 6 lost both: floored at one third, so 2's opponents average (1/2 + 1/3) / 2.
        assertEquals((0.5 + 1.0 / 3) / 2, row(2).opponentsWinRate, 1e-9)
        // 1 beats 2 on the opponents' match-win rate although 2 won more of its games.
        assertTrue(row(2).gameWinRate > row(1).gameWinRate)
        assertTrue(place(1) < place(2))
        // 4 and 1 have the same opponents' match-win rate: 4's better game-win rate decides,
        // although 1's opponents won more of their games.
        assertEquals(row(1).opponentsWinRate, row(4).opponentsWinRate, 1e-9)
        assertTrue(row(1).opponentsGameWinRate > row(4).opponentsGameWinRate)
        assertTrue(place(4) < place(1))
    }

    @Test
    fun swissWithoutCutEndsWithTheLeader() {
        var t = swiss(4)
        t = playRound(t)
        assertNull(t.champion)
        t = playRound(Tournaments.pairNextRound(t))
        assertFalse(Tournaments.canPairNextRound(t))
        assertEquals(1, t.champion)
    }

    @Test
    fun topCutSeedsTheBestIntoABracket() {
        var t = swiss(8, topCut = 4)
        repeat(t.swissRounds) { i ->
            if (i > 0) t = Tournaments.pairNextRound(t)
            t = playRound(t)
        }
        assertTrue(Tournaments.canStartTopCut(t))
        t = Tournaments.startTopCut(t)
        val seeds = Swiss.topCut(t, 4)
        val semis = t.round(Stage.ELIMINATION, 1)
        assertEquals(setOf(seeds[0], seeds[3]), setOf(semis[0].a, semis[0].b))
        while (Tournaments.pending(t).isNotEmpty()) t = playRound(t)
        assertEquals(1, t.champion)
    }

    @Test
    fun unpairWhileTheRoundIsUntouched() {
        var t = playRound(swiss(6))
        t = Tournaments.pairNextRound(t)
        assertTrue(Tournaments.canUnpairLastRound(t))
        assertEquals(1, Tournaments.currentSwissRound(Tournaments.unpairLastRound(t)))
        t = Tournaments.record(t, Tournaments.pending(t).first(), 1, 0)
        assertFalse(Tournaments.canUnpairLastRound(t))
    }

    /** Random results, a draw now and then: what friends actually enter. */
    private fun playRandom(t: Tournament, random: Random): Tournament = Tournaments.pending(t).fold(t) { acc, m ->
        when (random.nextInt(6)) {
            0 -> Tournaments.record(acc, m, 1, 1, draw = true)
            1, 2 -> Tournaments.record(acc, m, 2, random.nextInt(2))
            else -> Tournaments.record(acc, m, random.nextInt(2), 2)
        }
    }

    private fun assertFairSwiss(t: Tournament, label: String) {
        val real = t.matches.filter { it.stage == Stage.SWISS && !it.isBye }.map { setOf(it.a, it.b) }
        assertEquals(real.size, real.toSet().size, "rematch $label")
        val byes = t.matches.filter { it.isBye }.map { it.a ?: it.b }
        assertEquals(byes.size, byes.toSet().size, "second bye $label")
        (1..t.swissRounds).forEach { r ->
            val seated = t.round(Stage.SWISS, r).flatMap { listOfNotNull(it.a, it.b) }
            assertEquals(t.players.map { it.id }.sorted(), seated.sorted(), "round $r $label")
        }
    }

    /**
     * Setup lets a Swiss run more rounds than recommended, up to everyone meeting everyone: every
     * round count, from the recommended one up, still pairs with no rematch and one bye each.
     */
    @Test
    fun anyRoundCountSetupOffersPairsWithoutRematches() {
        for (n in 3..12) {
            for (rounds in Swiss.recommendedRounds(n)..Swiss.maxRounds(n)) {
                for (seed in 1..20) {
                    val random = Random(seed * 100 + n)
                    var t = Tournaments.create(
                        "t",
                        "League",
                        0,
                        (1..n).map { "P$it" },
                        Format.SWISS,
                        swissRounds = rounds,
                        random = random
                    )
                    while (true) {
                        t = playRandom(t, random)
                        if (!Tournaments.canPairNextRound(t)) break
                        t = Tournaments.pairNextRound(t, random)
                    }
                    assertTrue(t.isSwissOver)
                    assertFairSwiss(t, "n=$n rounds=$rounds seed=$seed")
                }
            }
        }
    }

    /** Past the recommended rounds the winners still meet: the top two of the table play each other. */
    @Test
    fun pastTheRecommendedRoundsTheLeadersStillMeet() {
        var t = Tournaments.create(
            "t",
            "League",
            0,
            (1..8).map {
                "P$it"
            },
            Format.SWISS,
            swissRounds = 5,
            random = Random(3)
        )
        repeat(3) {
            t = playRound(t)
            t = Tournaments.pairNextRound(t)
        }
        val table = Standings.of(t).map { it.player }
        val top = t.round(Stage.SWISS, 4).first()
        assertTrue(table.indexOf(top.a!!) <= 1 || table.indexOf(top.b!!) <= 1, "top table $top")
    }

    /** The biggest field playing every round it can: each round pairs at once, with no rematch. */
    @Test
    fun sixtyFourPlayersAndSixtyThreeRoundsPairQuickly() {
        val random = Random(7)
        var t = Tournaments.create(
            "t",
            "Big",
            0,
            (1..64).map {
                "P$it"
            },
            Format.SWISS,
            swissRounds = 63,
            random = random
        )
        val started = System.nanoTime()
        while (true) {
            t = playRandom(t, random)
            if (!Tournaments.canPairNextRound(t)) break
            t = Tournaments.pairNextRound(t, random)
        }
        val seconds = (System.nanoTime() - started) / 1e9
        assertTrue(seconds < 30, "took $seconds s")
        assertEquals(63, Tournaments.currentSwissRound(t))
        assertFairSwiss(t, "64 players")
    }

    /**
     * A tournament paired before the rotation (rounds that don't follow it) still gets its next
     * round, through a bounded search, rematching only when nothing else is left.
     */
    @Test
    fun aTournamentPairedTheOldWayStillGetsItsNextRound() {
        fun m(round: Int, slot: Int, a: Int, b: Int?) = Match(
            Stage.SWISS,
            round,
            slot,
            a,
            b,
            if (b ==
                null
            ) {
                0
            } else {
                2
            },
            0
        )
        val t = Tournament(
            "t",
            "League",
            epochDay = 0,
            format = Format.SWISS,
            swissRounds = 5,
            players = (1..6).map { Player(it, "P$it") },
            matches = listOf(
                m(1, 0, 1, 2), m(1, 1, 3, 4), m(1, 2, 5, 6),
                m(2, 0, 1, 3), m(2, 1, 2, 5), m(2, 2, 4, 6),
                m(3, 0, 1, 4), m(3, 1, 2, 6), m(3, 2, 3, 5),
                m(4, 0, 1, 5), m(4, 1, 2, 3), m(4, 2, 4, 6)
            )
        )
        val next = Tournaments.pairNextRound(t)
        assertEquals(5, Tournaments.currentSwissRound(next))
        assertEquals(6, next.round(Stage.SWISS, 5).flatMap { listOfNotNull(it.a, it.b) }.toSet().size)
    }

    /**
     * A Swiss result corrected after the top cut started: while the cut has no result it is seeded
     * again from the new table; cleared, the Swiss is not over and the cut goes until it is.
     */
    @Test
    fun aSwissResultChangedAfterTheCutSeedsItAgain() {
        var t = swiss(8, topCut = 4)
        repeat(t.swissRounds) { i ->
            if (i > 0) t = Tournaments.pairNextRound(t)
            t = playRound(t)
        }
        t = Tournaments.startTopCut(t)
        val before = Swiss.topCut(t, 4)
        // Turn round 1 around until the four in the cut change.
        val flipped = t.round(Stage.SWISS, 1).filter { !it.isBye }.fold(t) { acc, m ->
            Tournaments.record(acc, acc.round(Stage.SWISS, 1).single { it.slot == m.slot }, m.winsB, m.winsA)
        }
        val after = Swiss.topCut(flipped, 4)
        assertTrue(before != after)
        val semis = flipped.round(Stage.ELIMINATION, 1)
        assertEquals(setOf(after[0], after[3]), setOf(semis[0].a, semis[0].b))
        assertEquals(setOf(after[1], after[2]), setOf(semis[1].a, semis[1].b))

        val cleared = Tournaments.clear(flipped, flipped.round(Stage.SWISS, 1).first())
        assertEquals(0, cleared.eliminationRounds)
        assertFalse(Tournaments.canStartTopCut(cleared))

        // Once the cut has a result it stays as it is.
        val started = Tournaments.record(flipped, semis[0], 2, 0)
        val late = Tournaments.record(started, started.round(Stage.SWISS, 1).first(), 0, 2)
        assertEquals(started.round(Stage.ELIMINATION, 1), late.round(Stage.ELIMINATION, 1))
    }
}
