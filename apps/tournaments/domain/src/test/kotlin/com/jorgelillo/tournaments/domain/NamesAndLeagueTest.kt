package com.jorgelillo.tournaments.domain

import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

/** New names for a tournament under way, and the league: a Swiss where everyone meets. */
class NamesAndLeagueTest {
    private val cup = Tournaments.create(
        "c",
        "Frday cup",
        0,
        listOf("Ana", "Jsoe", "Eva"),
        Format.ELIMINATION,
        game = "Fifa",
        random = Random(1)
    )

    @Test
    fun aTypoIsFixedAndNothingElseMoves() {
        val fixed = Tournaments.rename(cup, " Friday cup ", "FIFA", mapOf(2 to "José "))
        assertEquals("Friday cup", fixed.name)
        assertEquals("FIFA", fixed.game)
        assertEquals(listOf("Ana", "José", "Eva"), fixed.players.map { it.name })
        assertEquals(cup.matches, fixed.matches)
        assertEquals(cup.revision + 1, fixed.revision, "a newer copy for a link")
        assertTrue(Share.isWellFormed(fixed))
    }

    @Test
    fun aBlankNameKeepsTheOldOneAndTheGameCanBeEmptied() {
        val t = Tournaments.rename(cup, "  ", "", mapOf(1 to " "))
        assertEquals(cup.name, t.name)
        assertEquals("", t.game)
        assertEquals("Ana", t.players.first().name)
    }

    @Test
    fun twoPlayersCannotEndUpWithOneName() {
        assertEquals(cup, Tournaments.rename(cup, cup.name, cup.game, mapOf(2 to " ana")))
        assertEquals(cup, Tournaments.rename(cup, cup.name, cup.game, mapOf(1 to "Jsoe", 2 to "")), "Jsoe keeps it")
        assertEquals("ana", Tournaments.repeatedName(listOf("Ana", " ana", "Eva")))
        assertEquals(null, Tournaments.repeatedName(listOf("Ana", "", " ")))
    }

    @Test
    fun savingTheSameNamesChangesNothing() {
        assertEquals(cup, Tournaments.rename(cup, cup.name, cup.game, cup.players.associate { it.id to it.name }))
    }

    @Test
    fun aLeagueIsASwissWhereEveryoneMeetsEveryoneOnce() {
        for (n in 3..8) {
            var t = Tournaments.create(
                "l",
                "League",
                0,
                (1..n).map { "P$it" },
                Format.SWISS,
                swissRounds = Swiss.maxRounds(n),
                random = Random(1)
            )
            assertTrue(t.isLeague)
            while (true) {
                t = Tournaments.pending(t).fold(t) { acc, m -> Tournaments.record(acc, m, 2, 0) }
                if (!Tournaments.canPairNextRound(t)) break
                t = Tournaments.pairNextRound(t, Random(1))
            }
            val met = t.matches.filterNot { it.isBye }.map { setOf(it.a, it.b) }
            assertEquals(n * (n - 1) / 2, met.size)
            assertEquals(met.size, met.toSet().size)
        }
        assertFalse(cup.isLeague)
        val swiss = Tournaments.create("s", "S", 0, (1..8).map { "P$it" }, Format.SWISS, random = Random(1))
        assertFalse(swiss.isLeague)
        assertFalse(swiss.copy(swissRounds = 7, topCut = 4).isLeague, "a knockout decides it")
    }
}
