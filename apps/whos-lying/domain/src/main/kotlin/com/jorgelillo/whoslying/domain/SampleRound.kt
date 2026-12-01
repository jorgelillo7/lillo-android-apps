package com.jorgelillo.whoslying.domain

import kotlin.random.Random

/**
 * The practice round a first-time host can try from the home: three made-up players, an Original
 * game with one hinted impostor, always the same deal. It is played apart from the group's games:
 * nothing of it is saved, scored or remembered as a played word.
 */
object SampleRound {
    const val PLAYERS = 3
    private const val SEED = 7

    /** [players] (three names) dealt the first word of [packs]' food pack, or of the first pack. */
    fun deal(players: List<String>, packs: List<WordPack>): Game {
        require(players.size == PLAYERS) { "A sample round has $PLAYERS players" }
        val pack = packs.firstOrNull { it.id == "food" } ?: packs.first()
        val settings = GameSettings(GameMode.ORIGINAL, impostors = 1, impostorHint = true)
        return Game.deal(players, settings, pack, pack.entries.first(), Random(SEED))
    }
}
