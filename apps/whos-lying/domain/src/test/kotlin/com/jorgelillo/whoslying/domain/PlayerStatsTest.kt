package com.jorgelillo.whoslying.domain

import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals

class PlayerStatsTest {
    private val pack = WordPack("p", "P", "📝", listOf(Entry("Playa", listOf("Piscina"))))
    private val players = listOf("Ana", "Bea", "Carlos", "Dani", "Eva")

    private fun deal(settings: GameSettings) = Game.deal(players, settings, pack, pack.entries.first(), Random(3))

    private fun Game.with(role: Role) = cards.filter { it.role == role }.map { it.player }

    @Test
    fun aCaughtImpostorAndTheCiviliansWhoWonAreCounted() {
        val dealt = deal(GameSettings())
        val impostor = dealt.with(Role.IMPOSTOR).single()
        val stats = PlayerStats.after(dealt.eliminate(impostor), emptyMap())
        assertEquals(PlayerStats(impostor = 1, caught = 1), stats[impostor])
        dealt.with(Role.CIVILIAN).forEach { assertEquals(PlayerStats(civilian = 1, civilianWins = 1), stats[it]) }
    }

    @Test
    fun gamesAddUpAndAJournalistsGuessWinsAlone() {
        val dealt = deal(GameSettings(GameMode.MYSTERIOUS, journalists = 1))
        val journalist = dealt.with(Role.JOURNALIST).single()
        val impostor = dealt.with(Role.IMPOSTOR).single()
        val guessed = dealt.eliminate(journalist).settleGuess(right = true)
        val stats = PlayerStats.after(guessed, PlayerStats.after(guessed, emptyMap()))
        assertEquals(PlayerStats(journalist = 2, journalistWins = 2), stats[journalist])
        assertEquals(PlayerStats(impostor = 2), stats[impostor], "neither caught nor a winner")
    }

    @Test
    fun chaosAndGamesEndedEarlyDoNotCount() {
        val before = mapOf("Ana" to PlayerStats(civilian = 3))
        assertEquals(before, PlayerStats.after(deal(GameSettings()).reveal(), before))
        val chaos = deal(GameSettings(GameMode.CHAOS))
        val over = players.fold(chaos) { game, player -> if (game.isOver) game else game.eliminate(player) }
        assertEquals(before, PlayerStats.after(over, before))
    }

    @Test
    fun twoRecordsAddUp() {
        assertEquals(
            PlayerStats(8, 10, 12, 14, 16, 18, 20),
            PlayerStats(1, 2, 3, 4, 5, 6, 7) + PlayerStats(7, 8, 9, 10, 11, 12, 13)
        )
    }

    @Test
    fun theBestLiarsComeFirst() {
        val stats = mapOf(
            "eva" to PlayerStats(impostor = 2, impostorWins = 1, caught = 1),
            "Dani" to PlayerStats(civilian = 9, civilianWins = 9),
            "Ana" to PlayerStats(impostor = 3, impostorWins = 2, caught = 1),
            "Bea" to PlayerStats(impostor = 1, impostorWins = 1)
        )
        assertEquals(listOf("Ana", "Bea", "eva", "Dani"), PlayerStats.ranked(stats).map { it.first })
    }
}
