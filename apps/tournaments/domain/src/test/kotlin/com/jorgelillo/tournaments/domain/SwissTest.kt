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

    private fun playOut(
        n: Int,
        rounds: Int,
        random: Random,
        onPaired: (before: Tournament, after: Tournament) -> Unit = {
                _,
                _
            ->
        }
    ): Tournament {
        var t = Tournaments.create(
            "t",
            "League",
            0,
            (1..n).map {
                "P$it"
            },
            Format.SWISS,
            swissRounds = rounds,
            random = random
        )
        while (true) {
            t = playRandom(t, random)
            if (!Tournaments.canPairNextRound(t)) break
            val before = t
            t = Tournaments.pairNextRound(t, random)
            onPaired(before, t)
        }
        return t
    }

    /**
     * Up to the recommended rounds pairing is the released app's: the pairings it made for 3 to 16
     * players, five seeds each, random results and draws, come out the same.
     */
    @Test
    fun upToTheRecommendedRoundsPairingIsTheReleasedOne() {
        val expected = checkNotNull(javaClass.getResource("/released-swiss-pairings.txt")).readText().lines()
            .filter { it.isNotBlank() }
        val actual = (3..16).flatMap { n ->
            (1..5).map { seed ->
                val t = playOut(n, Swiss.recommendedRounds(n), Random(seed * 1000 + n))
                val pairs = (1..t.swissRounds).joinToString(" | ") { r ->
                    t.round(Stage.SWISS, r).joinToString(" ") { "${it.a}-${it.b ?: "bye"}" }
                }
                "$n $seed $pairs"
            }
        }
        assertEquals(expected, actual)
    }

    /** Whether any pairing of [players] avoids a rematch, a bye going to someone who had none. */
    private fun rematchFreePairingExists(t: Tournament, round: Int): Boolean {
        val previous = t.matches.filter { it.stage == Stage.SWISS && it.round < round }
        val met = previous.filter { !it.isBye }.map { setOf(it.a, it.b) }.toSet()
        val hadBye = previous.filter { it.isBye }.mapNotNull { it.a ?: it.b }.toSet()
        fun pairs(pool: List<Int>): Boolean {
            if (pool.isEmpty()) return true
            val first = pool.first()
            return pool.drop(1).any { other -> setOf(first, other) !in met && pairs(pool - first - other) }
        }
        val ids = t.players.map { it.id }
        return if (ids.size % 2 == 0) pairs(ids) else ids.filter { it !in hadBye }.any { pairs(ids - it) }
    }

    /**
     * Past the recommended rounds, below the last two counts, each round pairs by points with no
     * rematch and no second bye whenever such a pairing exists (checked by trying them all).
     */
    @Test
    fun extraRoundsAvoidARematchWhileAPairingWithoutOneExists() {
        for (n in 5..10) {
            for (rounds in Swiss.recommendedRounds(n) + 1 until Swiss.maxRounds(n) - 1) {
                for (seed in 1..20) {
                    playOut(n, rounds, Random(seed * 100 + n)) { before, after ->
                        val round = Tournaments.currentSwissRound(after)
                        val repeated = after.round(Stage.SWISS, round).any { m ->
                            before.matches.any { it.stage == Stage.SWISS && setOf(it.a, it.b) == setOf(m.a, m.b) }
                        }
                        if (repeated) {
                            assertFalse(
                                rematchFreePairingExists(before, round),
                                "n=$n rounds=$rounds seed=$seed round=$round"
                            )
                        }
                    }
                }
            }
        }
    }

    /**
     * A Swiss set to the last two counts setup offers (everyone meets everyone, or all but one)
     * follows the round-robin rotation: no rematch and one bye each, always.
     */
    @Test
    fun theLastTwoRoundCountsNeverRematch() {
        for (n in 3..16) {
            for (rounds in Swiss.recommendedRounds(n)..Swiss.maxRounds(n)) {
                if (!Swiss.usesRotation(n, rounds)) continue
                for (seed in 1..20) {
                    val t = playOut(n, rounds, Random(seed * 100 + n))
                    assertTrue(t.isSwissOver)
                    assertFairSwiss(t, "n=$n rounds=$rounds seed=$seed")
                }
            }
        }
        assertEquals(listOf(6, 7), (1..7).filter { Swiss.usesRotation(8, it) })
        assertEquals(listOf(4, 5), (1..5).filter { Swiss.usesRotation(6, it) })
    }

    /** The biggest field, on the rotation (63 rounds) and on the search (61 rounds): every round pairs at once. */
    @Test
    fun sixtyFourPlayersPairQuicklyForEveryRound() {
        for (rounds in listOf(63, 61)) {
            val started = System.nanoTime()
            val t = playOut(64, rounds, Random(rounds))
            val seconds = (System.nanoTime() - started) / 1e9
            assertTrue(seconds < 30, "$rounds rounds took $seconds s")
            assertEquals(rounds, Tournaments.currentSwissRound(t))
            if (rounds == 63) assertFairSwiss(t, "64 players") else assertTrue(t.isSwissOver)
        }
    }

    /**
     * A crafted link: 64 players, groups of 33 and 31, 62 rounds in which every match was across
     * the groups. No pairing avoids a rematch, so the search spends its whole budget: it still
     * answers in well under a second.
     */
    @Test
    fun aCraftedHistoryThatExhaustsTheSearchStillPairsQuickly() {
        val matches = (1..62).flatMap { r ->
            (0 until 32).map { s -> Match(Stage.SWISS, r, s, 1 + (r + s) % 33, 34 + s % 31, 2, 0) }
        }
        val t = Tournament(
            "x",
            "Crafted",
            epochDay = 0,
            format = Format.SWISS,
            swissRounds = 63,
            players = (1..64).map { Player(it, "P$it") },
            matches = matches
        )
        assertTrue(Share.isWellFormed(t))
        val started = System.nanoTime()
        val next = Tournaments.pairNextRound(t)
        val seconds = (System.nanoTime() - started) / 1e9
        assertEquals(63, Tournaments.currentSwissRound(next))
        assertTrue(seconds < 1, "took $seconds s")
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
