package com.jorgelillo.whoslying.domain

import kotlinx.serialization.Serializable

/** What a player has done over every scored game, match after match: games and wins on each side. */
@Serializable
data class PlayerStats(
    val impostor: Int = 0,
    val impostorWins: Int = 0,
    /** Games as an impostor in which the group voted them out. */
    val caught: Int = 0,
    val civilian: Int = 0,
    val civilianWins: Int = 0,
    val journalist: Int = 0,
    val journalistWins: Int = 0
) {
    /** Two records as one: a player who had two names. */
    operator fun plus(other: PlayerStats) = PlayerStats(
        impostor + other.impostor,
        impostorWins + other.impostorWins,
        caught + other.caught,
        civilian + other.civilian,
        civilianWins + other.civilianWins,
        journalist + other.journalist,
        journalistWins + other.journalistWins
    )

    companion object {
        /** [stats] with a finished [game] added; the same for one that does not count (Chaos, ended early). */
        fun after(game: Game, stats: Map<String, PlayerStats>): Map<String, PlayerStats> {
            if (!game.scored || !Match.counts(game.outcome)) return stats
            val winners = Scoring.points(game).keys
            val alive = game.alive.map { it.player }.toSet()
            return stats + game.cards.associate { card ->
                val before = stats[card.player] ?: PlayerStats()
                val won = if (card.player in winners) 1 else 0
                card.player to when (card.role) {
                    Role.IMPOSTOR -> before.copy(
                        impostor = before.impostor + 1,
                        impostorWins = before.impostorWins + won,
                        caught = before.caught + if (card.player in alive) 0 else 1
                    )

                    Role.CIVILIAN -> before.copy(
                        civilian = before.civilian + 1,
                        civilianWins = before.civilianWins + won
                    )

                    Role.JOURNALIST -> before.copy(
                        journalist = before.journalist + 1,
                        journalistWins = before.journalistWins + won
                    )
                }
            }
        }

        /** The best liars first: most games won as an impostor, then fewest times caught, then by name. */
        fun ranked(stats: Map<String, PlayerStats>): List<Pair<String, PlayerStats>> = stats.toList().sortedWith(
            compareByDescending<Pair<String, PlayerStats>> { it.second.impostorWins }
                .thenBy { it.second.caught }
                .thenBy { it.first.lowercase() }
        )
    }
}
