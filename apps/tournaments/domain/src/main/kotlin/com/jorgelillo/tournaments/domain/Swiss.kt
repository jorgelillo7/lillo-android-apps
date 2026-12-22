package com.jorgelillo.tournaments.domain

import kotlin.math.abs
import kotlin.math.ceil
import kotlin.math.ln
import kotlin.math.round
import kotlin.random.Random

/**
 * One row of the Swiss table, ranked like Magic / Pokémon / Lorcana organised play: points (win 3,
 * draw 1, loss 0; a bye counts as a win), then OMW, GW and OGW, each floored at 33 %.
 */
data class Standing(
    val player: Int,
    val points: Int,
    val wins: Int,
    val draws: Int,
    val losses: Int,
    /** Opponents' match-win percentage (each floored at 33 %), the usual first tie-breaker. */
    val opponentsWinRate: Double,
    /** Games won / games played (floored at 33 %), the second tie-breaker. */
    val gameWinRate: Double,
    /** Opponents' game-win percentage, the third. */
    val opponentsGameWinRate: Double
) {
    /** Nothing in the rules separates the two: same points and same tie-breakers. */
    fun isLevelWith(other: Standing): Boolean = points == other.points &&
        opponentsWinRate == other.opponentsWinRate &&
        gameWinRate == other.gameWinRate &&
        opponentsGameWinRate == other.opponentsGameWinRate
}

object Standings {
    const val WIN = 3
    const val DRAW = 1
    private const val FLOOR = 1.0 / 3

    /** The table decides the title: every round of a Swiss without a cut is in. */
    private fun decides(t: Tournament): Boolean = t.format == Format.SWISS && t.topCut == 0 && t.isSwissOver

    /**
     * The place of each row of [table] (`of(t)`): in a finished Swiss without a cut, players level on
     * everything share theirs (1, 1, 3); before that, or with a cut to seed, one each, in table order.
     */
    fun places(t: Tournament, table: List<Standing>): List<Int> {
        val decides = decides(t)
        return table.mapIndexed { i, row -> if (decides) table.indexOfFirst(row::isLevelWith) + 1 else i + 1 }
    }

    /** Ranking after the Swiss rounds played so far (or of all matches in an elimination). */
    fun of(t: Tournament): List<Standing> {
        val decides = decides(t)

        // An average's last digits depend on the order it is added up in: rounded, equal ones are equal.
        // Only for the title: while rounds are still paired, the pairings stay the released ones.
        fun mean(rates: List<Double>): Double = when {
            rates.isEmpty() -> 0.0
            decides -> round(rates.average() * 1e9) / 1e9
            else -> rates.average()
        }
        val stage = if (t.format == Format.SWISS) Stage.SWISS else Stage.ELIMINATION
        val played = t.matches.filter { it.stage == stage && it.isDone(t.bestOf) }
        fun record(p: Int): Triple<Int, Int, Int> {
            var w = 0
            var d = 0
            var l = 0
            played.filter { it.involves(p) }.forEach { m ->
                when {
                    m.draw -> d++
                    m.winner(t.bestOf) == p -> w++
                    else -> l++
                }
            }
            return Triple(w, d, l)
        }
        fun matchWinRate(p: Int): Double {
            val (w, d, l) = record(p)
            val n = w + d + l
            return if (n == 0) FLOOR else ((w * WIN + d * DRAW).toDouble() / (n * WIN)).coerceAtLeast(FLOOR)
        }
        fun gameWinRate(p: Int): Double {
            val games = played.filter { it.involves(p) && !it.isBye }
            val won = games.sumOf { if (it.a == p) it.winsA else it.winsB }
            val total = games.sumOf { it.winsA + it.winsB }
            return if (total == 0) FLOOR else (won.toDouble() / total).coerceAtLeast(FLOOR)
        }
        return t.players.map { player ->
            val p = player.id
            val (w, d, l) = record(p)
            val opponents = played.filter { it.involves(p) && !it.isBye }.mapNotNull { it.opponentOf(p) }
            Standing(
                player = p,
                points = w * WIN + d * DRAW,
                wins = w,
                draws = d,
                losses = l,
                opponentsWinRate = mean(opponents.map(::matchWinRate)),
                gameWinRate = gameWinRate(p),
                opponentsGameWinRate = mean(opponents.map(::gameWinRate))
            )
        }.sortedWith(
            compareByDescending<Standing> { it.points }
                .thenByDescending { it.opponentsWinRate }
                .thenByDescending { it.gameWinRate }
                .thenByDescending { it.opponentsGameWinRate }
                .thenBy { t.players.indexOfFirst { p -> p.id == it.player } }
        )
    }
}

object Swiss {

    /** The usual number of rounds: enough for one undefeated player (log2 of the field). */
    fun recommendedRounds(players: Int): Int = ceil(ln(players.coerceAtLeast(2).toDouble()) / ln(2.0)).toInt()

    /** The most rounds a field can play without a rematch: everyone meets everyone (and, if odd, sits out once). */
    fun maxRounds(players: Int): Int = maxOf(1, players - 1 + players % 2)

    /**
     * A Swiss set to this many rounds pairs every round after the first from a round-robin rotation:
     * the last two counts setup offers ([maxRounds] and one less), where pairing by points left a
     * rematch in 6 to 25 % of tournaments of 8 to 16 players.
     */
    fun usesRotation(players: Int, rounds: Int): Boolean =
        rounds > recommendedRounds(players) && rounds >= maxRounds(players) - 1

    /**
     * Pairings for the next round. Round 1 is a random draw. Then players go by points, each with
     * the closest one they haven't played yet. Up to the recommended rounds the lowest-ranked player
     * without a bye gets it (odd fields) and, if no pairing avoids a rematch, players pair in table
     * order. Past them the bye is chosen inside the search, which is bounded, and if no pairing
     * avoids a rematch each player takes the nearest one not met, else the nearest. A Swiss set to
     * [usesRotation]'s counts follows a round-robin rotation seated from round 1 instead (no
     * rematch, one bye each), each round the unused one closest to the standings; one whose rounds
     * don't follow it (paired by an earlier version) goes by points. Players who left
     * ([Tournament.dropped]) are not paired: in the rotation, whoever was to meet one has the bye.
     */
    fun pairRound(t: Tournament, round: Int, random: Random): List<Match> {
        val previous = t.matches.filter { it.stage == Stage.SWISS && it.round < round }
        val ranking = if (round == 1) {
            t.players.map { it.id }.shuffled(random)
        } else {
            Standings.of(t).map { it.player }.filterNot { it in t.dropped }
        }
        if (round > 1 && usesRotation(t.players.size, t.swissRounds)) {
            RoundRobin.of(previous, t.players.size)?.next(ranking)?.let {
                return toMatches(round, it, ranking)
            }
        }
        val met = HashSet<Long>()
        previous.forEach { m -> if (m.a != null && m.b != null) met += pairKey(m.a, m.b) }
        val played = { x: Int, y: Int -> pairKey(x, y) in met }
        val hadBye = previous.filter { it.isBye }.mapNotNull { it.a ?: it.b }.toSet()
        val extraRound = round > recommendedRounds(t.players.size)
        val byeCandidates: List<Int?> = when {
            ranking.size % 2 == 0 -> listOf(null)

            // With someone gone the usual bye can leave only rematches: every other one is tried, a second bye last.
            t.dropped.isNotEmpty() -> ranking.reversed().sortedBy { it in hadBye }

            !extraRound -> listOf(ranking.lastOrNull { it !in hadBye } ?: ranking.last())

            else -> ranking.reversed().filter { it !in hadBye }.ifEmpty { listOf(ranking.last()) }
        }
        val budget = Budget(SEARCH_STEPS)
        for (bye in byeCandidates) {
            val pool = ranking.filter { it != bye }
            pairWithoutRematches(pool, played, budget)?.let { return toMatches(round, it + (bye to null), ranking) }
            if (budget.spent) break
        }
        val bye = byeCandidates.first()
        val pool = ranking.filter { it != bye }
        val fallback = if (extraRound ||
            t.dropped.isNotEmpty()
        ) {
            fewestRematches(pool, played)
        } else {
            pool.chunked(2).map { it[0] to it[1] }
        }
        return toMatches(round, fallback + (bye to null), ranking)
    }

    private fun pairKey(x: Int, y: Int): Long = minOf(x, y).toLong() shl 32 or maxOf(x, y).toLong()

    /** Real pairs top table first (by the better-ranked player), the bye last. */
    private fun toMatches(round: Int, pairs: List<Pair<Int?, Int?>>, ranking: List<Int>): List<Match> {
        val rank = ranking.withIndex().associate { (i, p) -> p to i }
        val (real, byes) = pairs.filter { it.first != null || it.second != null }.partition {
            it.first != null &&
                it.second != null
        }
        val ordered = real.sortedBy { (x, y) -> minOf(rank.getValue(x!!), rank.getValue(y!!)) } +
            byes.map { (x, y) -> (x ?: y) to null }
        return ordered.mapIndexed { slot, (x, y) -> Match(Stage.SWISS, round, slot, x, y) }
    }

    private class Budget(var left: Int) {
        val spent: Boolean get() = left <= 0
    }

    /** Backtracking: top-down, each player with the nearest-ranked opponent not met before. */
    private fun pairWithoutRematches(
        pool: List<Int>,
        played: (Int, Int) -> Boolean,
        budget: Budget
    ): List<Pair<Int?, Int?>>? {
        if (pool.isEmpty()) return emptyList()
        if (--budget.left < 0) return null
        val first = pool.first()
        for (i in 1 until pool.size) {
            val other = pool[i]
            if (played(first, other)) continue
            val rest = pool.filterIndexed { index, _ -> index != 0 && index != i }
            pairWithoutRematches(rest, played, budget)?.let { return listOf<Pair<Int?, Int?>>(first to other) + it }
            if (budget.spent) return null
        }
        return null
    }

    /** Each player, top-down, with the nearest-ranked one not met before, else the nearest. */
    private fun fewestRematches(pool: List<Int>, played: (Int, Int) -> Boolean): List<Pair<Int?, Int?>> {
        val left = pool.toMutableList()
        val pairs = mutableListOf<Pair<Int?, Int?>>()
        while (left.size >= 2) {
            val first = left.removeAt(0)
            val other = left.firstOrNull { !played(first, it) } ?: left.first()
            left.remove(other)
            pairs += first to other
        }
        return pairs
    }

    /**
     * The circle method: seat 0 stays, the others turn one seat each round, seat i meets seat
     * m - 1 - i. With an odd field seat 0 is empty: whoever faces it has the bye. [used]: the rounds
     * of the rotation already played.
     */
    private class RoundRobin(private val seats: List<Int?>, private val used: Set<Set<Set<Int?>>> = emptySet()) {
        private val size = seats.size

        fun round(k: Int): Set<Set<Int?>> {
            fun at(j: Int) = if (j == 0) seats[0] else seats[1 + (j - 1 + k) % (size - 1)]
            return (0 until size / 2).map { i -> setOf(at(i), at(size - 1 - i)) }.toSet()
        }

        /** The unused rotation round whose pairs are closest in the standings, or null if none is left. */
        fun next(ranking: List<Int>): List<Pair<Int?, Int?>>? {
            val rank = ranking.withIndex().associate { (i, p) -> p to i }
            fun distance(pair: Set<Int?>): Int {
                val (x, y) = pair.toList().let { it[0] to it.getOrNull(1) }
                return when {
                    x == null -> ranking.size - rank.getValue(y!!)
                    y == null -> ranking.size - rank.getValue(x)
                    else -> abs(rank.getValue(x) - rank.getValue(y))
                }
            }
            return (1 until size - 1).map(::round).filter { it !in used }
                .map { it.seating(ranking.toSet()) }
                .minByOrNull { r -> r.sumOf(::distance) }
                ?.map { pair -> pair.toList().let { it[0] to it.getOrNull(1) } }
        }

        companion object {
            /** This round with only [present] at the tables: whoever faces someone absent has the bye. */
            private fun Set<Set<Int?>>.seating(present: Set<Int?>): Set<Set<Int?>> = mapNotNull { pair ->
                val seated = pair.filter { it in present }
                seated.takeIf { it.isNotEmpty() }?.let { if (it.size == 1) setOf(it.single(), null) else it.toSet() }
            }.toSet()

            private fun pairsOf(round: List<Match>): Set<Set<Int?>> = round.map { setOf(it.a, it.b) }.toSet()

            /**
             * The rotation seated from round 1, if every round so far is one of its rounds (as those
             * still there then played it); null for a tournament paired otherwise.
             */
            fun of(previous: List<Match>, players: Int): RoundRobin? {
                val first = previous.filter { it.round == 1 }.sortedBy { it.slot }
                val size = players + players % 2
                if (first.size != size / 2) return null
                val (real, byes) = first.partition { it.a != null && it.b != null }
                if (byes.size != players % 2) return null
                val seats = arrayOfNulls<Int>(size)
                val pairs = byes.map { null to (it.a ?: it.b) } + real.map { it.a to it.b }
                pairs.forEachIndexed { i, (x, y) ->
                    seats[i] = x
                    seats[size - 1 - i] = y
                }
                val robin = RoundRobin(seats.toList())
                val rounds = (0 until size - 1).map(robin::round).toSet()
                val used = mutableSetOf<Set<Set<Int?>>>()
                for (played in previous.groupBy { it.round }.values.map(::pairsOf)) {
                    val present = played.flatten().filterNotNull().toSet()
                    used += rounds.firstOrNull { it !in used && it.seating(present) == played } ?: return null
                }
                return RoundRobin(seats.toList(), used)
            }
        }
    }

    /** Who goes through the top cut: those in the bracket or, before it is drawn, who would be ([topCut]). */
    fun throughCut(t: Tournament): Set<Int> = when {
        t.topCut == 0 -> emptySet()
        t.eliminationRounds == 0 -> topCut(t, t.topCut).toSet()
        else -> t.round(Stage.ELIMINATION, 1).flatMap { listOfNotNull(it.a, it.b) }.toSet()
    }

    /**
     * The row of [table] the cut's line goes under: the last player who goes through, further down
     * when someone above has left. -1 when no line is due: no cut, or nobody is left out.
     */
    fun cutRow(t: Tournament, table: List<Standing>): Int {
        val through = throughCut(t)
        return table.indexOfLast { it.player in through }.takeIf { it < table.lastIndex } ?: -1
    }

    /** Top-cut seeds: the best [cut] players of the Swiss table, in order; those who left only if nobody else is. */
    fun topCut(t: Tournament, cut: Int): List<Int> =
        Standings.of(t).map { it.player }.sortedBy { it in t.dropped }.take(cut)

    private const val SEARCH_STEPS = 50_000
}
