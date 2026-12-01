package com.jorgelillo.whoslying.domain

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotNull
import kotlin.test.assertTrue

class SampleRoundTest {
    private val players = listOf("Alex", "Sam", "Maya")

    @Test
    fun aSampleRoundIsTheSameOriginalGameOfThreeWithOneHintedImpostor() {
        for (language in listOf("es", "en")) {
            val packs = WordPacks.builtIn(language)
            val game = SampleRound.deal(players, packs)
            assertEquals(players, game.cards.map { it.player })
            val impostor = game.cards.single { it.role == Role.IMPOSTOR }
            assertNotNull(impostor.hint, language)
            assertTrue(game.cards.all { it.knowsRole })
            assertEquals(packs.first { it.id == "food" }.entries.first().word, game.civilianWord)
            assertEquals(
                impostor.player,
                SampleRound.deal(players, packs).cards.single {
                    it.role == Role.IMPOSTOR
                }.player
            )
        }
    }

    @Test
    fun anyVoteInTheSampleRoundEndsIt() {
        val game = SampleRound.deal(players, WordPacks.builtIn("en"))
        for (player in players) assertTrue(game.eliminate(player).isOver, player)
    }
}
