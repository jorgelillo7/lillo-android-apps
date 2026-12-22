package com.jorgelillo.tournaments.domain

import kotlin.random.Random

/** Everything the app does to a tournament. Pure: each call returns a new copy. */
object Tournaments {
    const val MIN_PLAYERS = 2
    const val MAX_PLAYERS = 64
    val BEST_OF = listOf(1, 3, 5)
    val TOP_CUTS = listOf(0, 2, 4, 8)

    fun create(
        id: String,
        name: String,
        epochDay: Long,
        names: List<String>,
        format: Format,
        bestOf: Int = 3,
        game: String = "",
        swissRounds: Int = Swiss.recommendedRounds(names.size),
        topCut: Int = 0,
        random: Random = Random.Default
    ): Tournament {
        require(names.size in MIN_PLAYERS..MAX_PLAYERS) { "players: ${names.size}" }
        require(bestOf in BEST_OF) { "bestOf: $bestOf" }
        val players = names.mapIndexed { i, n -> Player(i + 1, n.trim()) }
        val base = Tournament(
            id = id, name = name.trim(), game = game.trim(), epochDay = epochDay, bestOf = bestOf,
            format = format, players = players,
            swissRounds = if (format == Format.SWISS) swissRounds.coerceIn(1, Swiss.maxRounds(names.size)) else 0,
            topCut = if (format == Format.SWISS) fittingTopCut(topCut, names.size) else 0
        )
        return draw(base, random)
    }

    /** [topCut] if it leaves someone out of a field of [players], else no cut. */
    fun fittingTopCut(topCut: Int, players: Int): Int = topCut.takeIf { it < players } ?: 0

    /**
     * The random draw, again. Only before any result is in: otherwise [t] comes back as it is
     * (a second tap after the first one's results landed). Everyone is in it, those who had left too.
     */
    fun draw(t: Tournament, random: Random): Tournament {
        if (!canRedraw(t)) return t
        val matches = when (t.format) {
            Format.ELIMINATION -> Bracket.build(Bracket.draw(t.players, random))
            Format.SWISS -> Swiss.pairRound(t.copy(matches = emptyList()), 1, random)
        }
        return t.copy(matches = matches, dropped = emptyList(), revision = t.revision + 1)
    }

    fun canRedraw(t: Tournament): Boolean = t.matches.none { it.winsA + it.winsB > 0 || it.draw }

    /**
     * Records a result ("Pepe beat Luis 2-1", optional comment). A draw only exists in Swiss.
     * Later elimination rounds are refilled; if a changed result knocks a player out, the matches
     * they had already played further on are cleared.
     */
    fun record(
        t: Tournament,
        match: Match,
        winsA: Int,
        winsB: Int,
        comment: String = "",
        draw: Boolean = false
    ): Tournament {
        val needed = Match.needed(t.bestOf)
        require(winsA in 0..needed && winsB in 0..needed && !(winsA == needed && winsB == needed)) {
            "score $winsA-$winsB"
        }
        require(!draw || match.stage == Stage.SWISS) { "no draws in elimination" }
        val updated = match.copy(winsA = winsA, winsB = winsB, draw = draw && winsA == winsB, comment = comment.trim())
        val matches = t.matches.map { if (it.sameAs(match)) updated else it }
        val next = t.copy(matches = Bracket.advance(matches, t.bestOf), revision = t.revision + 1)
        return if (match.stage == Stage.SWISS && canReseedTopCut(t)) reseedTopCut(next) else next
    }

    /** The top cut has started: a Swiss result changed now may move who is in it. */
    fun topCutStarted(t: Tournament): Boolean = t.format == Format.SWISS && t.eliminationRounds > 0

    /** The top cut has started and none of its results is in: a Swiss change seeds it again. */
    fun canReseedTopCut(t: Tournament): Boolean =
        topCutStarted(t) && t.matches.none { it.stage == Stage.ELIMINATION && it.winsA + it.winsB > 0 }

    /** The cut seeded again from the Swiss table, or taken away while the Swiss rounds are not all decided. */
    private fun reseedTopCut(t: Tournament): Tournament {
        val swiss = t.copy(matches = t.matches.filter { it.stage == Stage.SWISS })
        return if (swiss.isSwissOver) {
            swiss.copy(matches = swiss.matches + Bracket.build(Swiss.topCut(swiss, t.topCut)))
        } else {
            swiss
        }
    }

    /** Wipes a result (the match is played again). */
    fun clear(t: Tournament, match: Match): Tournament = record(t, match, 0, 0)

    /** The next Swiss round can be paired once the current one is complete. */
    fun canPairNextRound(t: Tournament): Boolean {
        if (t.format != Format.SWISS) return false
        val current = currentSwissRound(t)
        return current < t.swissRounds && t.round(Stage.SWISS, current).all { it.isDone(t.bestOf) }
    }

    fun currentSwissRound(t: Tournament): Int =
        t.matches.filter { it.stage == Stage.SWISS }.maxOfOrNull { it.round } ?: 0

    /** [t] as it is when the round can't be paired (a second tap on the button). */
    fun pairNextRound(t: Tournament, random: Random = Random.Default): Tournament {
        if (!canPairNextRound(t)) return t
        val next = Swiss.pairRound(t, currentSwissRound(t) + 1, random)
        return t.copy(matches = t.matches + next, revision = t.revision + 1)
    }

    /** Undoes the last Swiss round's pairings while none of its results is in. */
    fun canUnpairLastRound(t: Tournament): Boolean {
        val current = currentSwissRound(t)
        return current > 1 && t.eliminationRounds == 0 &&
            t.round(Stage.SWISS, current).none { !it.isBye && (it.winsA + it.winsB > 0 || it.draw) }
    }

    /** [t] as it is when the round can no longer be undone. */
    fun unpairLastRound(t: Tournament): Tournament {
        if (!canUnpairLastRound(t)) return t
        val current = currentSwissRound(t)
        return t.copy(
            matches = t.matches.filterNot { it.stage == Stage.SWISS && it.round == current },
            revision =
                t.revision + 1
        )
    }

    fun canStartTopCut(t: Tournament): Boolean = t.topCut > 0 && t.isSwissOver && t.eliminationRounds == 0

    /** [t] as it is when the cut can't start (already started, Swiss not over). */
    fun startTopCut(t: Tournament): Tournament {
        if (!canStartTopCut(t)) return t
        return t.copy(matches = t.matches + Bracket.build(Swiss.topCut(t, t.topCut)), revision = t.revision + 1)
    }

    /** After some result, a round or the top cut is still to be drawn: only then does leaving change anything. */
    private fun canChangeWhoPlays(t: Tournament): Boolean = t.format == Format.SWISS && t.eliminationRounds == 0 &&
        (currentSwissRound(t) < t.swissRounds || t.topCut > 0) && !canRedraw(t)

    /** [player] can leave a Swiss while two others stay to be paired. */
    fun canDrop(t: Tournament, player: Int): Boolean = canChangeWhoPlays(t) && t.player(player) != null &&
        player !in t.dropped && t.players.size - t.dropped.size > MIN_PLAYERS

    /** [player] leaves: not in the next round nor in the top cut. [t] as it is when they can't ([canDrop]). */
    fun drop(t: Tournament, player: Int): Tournament =
        if (canDrop(t, player)) t.copy(dropped = t.dropped + player, revision = t.revision + 1) else t

    fun canReturn(t: Tournament, player: Int): Boolean = canChangeWhoPlays(t) && player in t.dropped

    /** [player] is back: in the next round and, if their place earns it, in the top cut. */
    fun comeBack(t: Tournament, player: Int): Tournament =
        if (canReturn(t, player)) t.copy(dropped = t.dropped - player, revision = t.revision + 1) else t

    /** A name that more than one of [names] is, or null. */
    fun repeatedName(names: List<String>): String? =
        names.filter { it.isNotBlank() }.groupBy(Stats::key).values.firstOrNull { it.size > 1 }?.last()?.trim()

    /**
     * New texts for a tournament under way: its name, its game and its players' [names] by id. A name
     * that is blank or missing keeps the old one. Results, pairings and links go by player id, so nothing
     * else moves. [t] as it is when nothing changes or two players would end up with one name.
     */
    fun rename(t: Tournament, name: String, game: String, names: Map<Int, String>): Tournament {
        val renamed = t.copy(
            name = name.trim().ifEmpty { t.name },
            game = game.trim(),
            players = t.players.map { p -> p.copy(name = names[p.id]?.trim().orEmpty().ifEmpty { p.name }) }
        )
        val clash = renamed.players != t.players && repeatedName(renamed.players.map { it.name }) != null
        return if (clash || renamed == t) t else renamed.copy(revision = t.revision + 1)
    }

    /** Matches that still need a result, in playing order. */
    fun pending(t: Tournament): List<Match> = t.matches
        .filter { it.a != null && it.b != null && !it.isDone(t.bestOf) }
        .sortedWith(compareBy({ it.stage != Stage.SWISS }, { it.round }, { it.slot }))

    /**
     * The knockout round to show first: the earliest with a match ready to play, else the last
     * (the final, decided or waiting for its players). 0 when there is no knockout.
     */
    fun currentEliminationRound(t: Tournament): Int =
        pending(t).firstOrNull { it.stage == Stage.ELIMINATION }?.round ?: t.eliminationRounds

    private fun Match.sameAs(other: Match) = stage == other.stage && round == other.round && slot == other.slot
}
