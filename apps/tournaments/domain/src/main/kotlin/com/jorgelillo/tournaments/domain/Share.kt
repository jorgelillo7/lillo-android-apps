package com.jorgelillo.tournaments.domain

import com.jorgelillo.core.sharelink.ShareLink
import java.time.LocalDate

/**
 * A whole tournament inside a link (`https://jorgelillo7.github.io/t/#…`), so it moves to another
 * phone with no account or server. A 16-player bracket with comments is well under 1 KB, small
 * enough for a QR code. Format: core/sharelink.
 */
object Share {
    const val HOST = ShareLink.HOST
    const val PATH = "/t/"
    const val QR_MAX_CHARS = ShareLink.QR_MAX_CHARS

    private val links = ShareLink(Tournament.serializer(), PATH) { it.takeIf(::isWellFormed) }

    fun encode(t: Tournament): String = links.encode(t)

    /**
     * The tournament in [code], or null if it isn't one of ours (truncated, other version…) or isn't
     * one the app could have made ([isWellFormed]): a link is untrusted input, and what it holds is
     * stored and drawn as is.
     */
    fun decode(code: String): Tournament? = links.decode(code)

    /** Longest texts the app lets anyone type: a link may carry nothing longer. */
    const val MAX_ID = 64
    const val MAX_NAME = 60
    const val MAX_GAME = 40
    const val MAX_PLAYER_NAME = 200
    const val MAX_COMMENT = 80

    /** Days the app can show: years 1 to 9999. */
    val DAYS = LocalDate.of(1, 1, 1).toEpochDay()..LocalDate.of(9999, 12, 31).toEpochDay()

    /** Far above the changes any tournament sees, far below an overflow. */
    const val MAX_REVISION = 1_000_000_000

    /**
     * Everything within what the app creates: texts and sizes, players with distinct ids, and each
     * match in a place the tournament has (a knockout round its bracket has, a Swiss round it plays,
     * a slot that round has, one match per place) between its own players, some of whom may have left. A knockout is whole,
     * every place of its bracket filled, or (a top cut not started yet) absent.
     */
    fun isWellFormed(t: Tournament): Boolean {
        val n = t.players.size
        // Every size below is worked out from these: a link can hold any number, so they are checked first.
        if (n !in Tournaments.MIN_PLAYERS..Tournaments.MAX_PLAYERS) return false
        if (t.topCut !in Tournaments.TOP_CUTS || t.bestOf !in Tournaments.BEST_OF) return false
        val ids = t.players.map { it.id }.toSet()
        val swiss = t.format == Format.SWISS
        val knockoutSize = when {
            !swiss -> Bracket.size(n)
            t.topCut > 0 -> Bracket.size(t.topCut)
            else -> 0
        }
        val knockoutRounds = if (knockoutSize == 0) 0 else Bracket.rounds(knockoutSize)
        val knockoutMatches = t.matches.count { it.stage == Stage.ELIMINATION }
        val wholeKnockout = knockoutMatches == knockoutSize - 1 || (swiss && knockoutMatches == 0)
        val needed = Match.needed(t.bestOf)
        fun inPlace(m: Match): Boolean = when (m.stage) {
            Stage.SWISS -> swiss && m.round in 1..t.swissRounds && m.slot in 0 until (n + 1) / 2
            Stage.ELIMINATION -> m.round in 1..knockoutRounds && m.slot in 0 until (knockoutSize shr m.round) && !m.draw
        }
        return t.id.length in 1..MAX_ID &&
            t.name.length <= MAX_NAME &&
            t.game.length <= MAX_GAME &&
            t.epochDay in DAYS &&
            ids.size == n &&
            t.players.all {
                it.id in 1..Tournaments.MAX_PLAYERS && it.name.isNotBlank() &&
                    it.name.length <= MAX_PLAYER_NAME
            } &&
            (if (swiss) t.swissRounds in 1..Swiss.maxRounds(n) else t.swissRounds == 0) &&
            t.dropped.distinct().size == t.dropped.size &&
            t.dropped.all { it in ids } &&
            (if (swiss) t.dropped.size <= n - Tournaments.MIN_PLAYERS else t.dropped.isEmpty()) &&
            (if (swiss) Tournaments.fittingTopCut(t.topCut, n) == t.topCut else t.topCut == 0) &&
            t.revision in 0..MAX_REVISION &&
            wholeKnockout &&
            t.matches.distinctBy { Triple(it.stage, it.round, it.slot) }.size == t.matches.size &&
            t.matches.all { m ->
                (m.a == null || m.a in ids) &&
                    (m.b == null || m.b in ids) &&
                    (m.a == null || m.a != m.b) &&
                    inPlace(m) &&
                    m.winsA in 0..needed &&
                    m.winsB in 0..needed &&
                    !(m.winsA == needed && m.winsB == needed) &&
                    (!m.draw || m.winsA == m.winsB) &&
                    m.comment.length <= MAX_COMMENT
            }
    }

    fun link(t: Tournament): String = links.link(t)

    /** The link to send, or null when the other phone would refuse it. */
    fun sendableLink(t: Tournament): String? = links.sendableLink(t)

    /** The tournament in a shared link, the website's `?d=` link, a chat message or a bare code; null if [decode] refuses it. */
    fun fromText(text: String): Tournament? = links.fromText(text)
}
