package com.jorgelillo.tournaments.domain

import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

/** A Swiss without a cut whose top players nothing separates: they share the title, whoever was typed first. */
class SharedTitleTest {
    private fun league(names: List<String>, matches: List<Match>, rounds: Int, topCut: Int = 0) = Tournament(
        "l",
        "League",
        epochDay = 0,
        format = Format.SWISS,
        swissRounds = rounds,
        topCut = topCut,
        players = names.mapIndexed { i, n -> Player(i + 1, n) },
        matches = matches
    )

    private fun m(round: Int, slot: Int, a: Int, b: Int, winsA: Int, winsB: Int) =
        Match(Stage.SWISS, round, slot, a, b, winsA, winsB, draw = winsA == winsB)

    private fun names(t: Tournament) = t.champions.map { t.player(it)!!.name }.toSet()

    private val drawnPair = league(listOf("Ana", "Luis"), listOf(m(1, 0, 1, 2, 1, 1)), rounds = 1)

    /** Ana and Luis beat Eva and Leo alike, then draw; Eva and Leo draw too. */
    private fun twoAndTwo(order: List<String>): Tournament {
        fun id(name: String) = order.indexOf(name) + 1
        return league(
            order,
            listOf(
                m(1, 0, id("Ana"), id("Eva"), 2, 0),
                m(1, 1, id("Luis"), id("Leo"), 2, 0),
                m(2, 0, id("Ana"), id("Luis"), 1, 1),
                m(2, 1, id("Eva"), id("Leo"), 1, 1)
            ),
            rounds = 2
        )
    }

    @Test
    fun twoPlayersWhoDrawShareTheTitle() {
        assertEquals(setOf("Ana", "Luis"), names(drawnPair))
        assertNull(drawnPair.champion, "no one of them is the champion alone")
        assertTrue(drawnPair.isOver)
    }

    @Test
    fun everyoneLevelSharesItHoweverMany() {
        for (n in listOf(4, 6, 8)) {
            var t = Tournaments.create("t", "T", 0, (1..n).map { "P$it" }, Format.SWISS, random = Random(1))
            while (true) {
                t = Tournaments.pending(t).fold(t) { acc, match -> Tournaments.record(acc, match, 1, 1, draw = true) }
                if (!Tournaments.canPairNextRound(t)) break
                assertFalse(t.isOver, "not before the last round")
                t = Tournaments.pairNextRound(t, Random(1))
            }
            assertEquals(n, t.champions.size)
            assertEquals(List(n) { 1 }, Standings.places(t, Standings.of(t)))
        }
    }

    @Test
    fun theOrderTheNamesWereTypedInDecidesNothing() {
        for (order in listOf(listOf("Ana", "Luis", "Eva", "Leo"), listOf("Leo", "Eva", "Luis", "Ana"))) {
            val t = twoAndTwo(order)
            assertEquals(setOf("Ana", "Luis"), names(t), "typed as $order")
            assertEquals(listOf(1, 1, 3, 3), Standings.places(t, Standings.of(t)))
        }
    }

    @Test
    fun oneTieBreakerIsEnoughForASingleChampion() {
        val t = twoAndTwo(listOf("Ana", "Luis", "Eva", "Leo")).let { t ->
            t.copy(matches = t.matches.map { if (it.round == 1 && it.slot == 1) it.copy(winsB = 1) else it })
        }
        assertEquals(setOf("Ana"), names(t))
        assertEquals(1, t.champion)
    }

    @Test
    fun aTopCutStillPlaysForTheTitle() {
        val t = drawnPair.copy(topCut = 2)
        assertTrue(t.champions.isEmpty())
        assertEquals(listOf(1, 2), Standings.places(t, Standings.of(t)))
    }

    @Test
    fun eachOneWhoSharesATitleHasItInTheHallOfFame() {
        val rows = Stats.of(listOf(drawnPair))
        assertEquals(listOf(1, 1), rows.map { it.titles })
        assertEquals(listOf(1, 1), Stats.places(rows), "level there too: the same medal")
        val four = Stats.of(listOf(twoAndTwo(listOf("Eva", "Ana", "Leo", "Luis"))))
        assertEquals(mapOf("Ana" to 1, "Luis" to 1, "Eva" to 0, "Leo" to 0), four.associate { it.name to it.titles })
        assertEquals(listOf(1, 1, 3, 3), Stats.places(four))
    }

    @Test
    fun theCsvNamesWhoSharesTheTitleAndIsAsBeforeOtherwise() {
        val lines = Stats.csv(drawnPair) { "Round ${it.round}" }.trim().lines()
        assertTrue(lines[0].endsWith(",winner,comment,shared_title"), lines[0])
        assertTrue(lines[1].endsWith(",draw,,Ana / Luis"), lines[1])
        val won = drawnPair.copy(matches = listOf(m(1, 0, 1, 2, 2, 0)))
        val alone = Stats.csv(won) { "Round ${it.round}" }.trim().lines()
        assertTrue(alone[0].endsWith(",winner,comment"), alone[0])
        assertTrue(alone[1].endsWith(",Ana,"), alone[1])
    }
}
