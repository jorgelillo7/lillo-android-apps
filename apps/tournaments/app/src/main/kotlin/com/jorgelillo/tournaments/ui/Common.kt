package com.jorgelillo.tournaments.ui

import android.content.res.Resources
import androidx.compose.runtime.Composable
import androidx.compose.ui.platform.LocalResources
import com.jorgelillo.tournaments.R
import com.jorgelillo.tournaments.domain.Format
import com.jorgelillo.tournaments.domain.Match
import com.jorgelillo.tournaments.domain.Stage
import com.jorgelillo.tournaments.domain.Tournament
import java.time.LocalDate
import java.time.format.DateTimeFormatter
import java.time.format.FormatStyle

fun formatDay(epochDay: Long): String =
    LocalDate.ofEpochDay(epochDay).format(DateTimeFormatter.ofLocalizedDate(FormatStyle.MEDIUM))

/** As many champions as a screen names before saying how many more there are. */
const val NAMED_CHAMPIONS = 8

/**
 * The champion's name, or the names of all who share the title: the first [NAMED_CHAMPIONS] and
 * how many more. Null until it is decided.
 */
fun Resources.championNames(t: Tournament): String? {
    val names = t.champions.map { t.player(it)?.name.orEmpty() }
    val shown = names.take(NAMED_CHAMPIONS).joinToString(", ")
    val more = names.size - NAMED_CHAMPIONS
    return when {
        names.isEmpty() -> null
        more > 0 -> getQuantityString(R.plurals.champions_more, more, shown, more)
        else -> shown
    }
}

fun today(): Long = LocalDate.now().toEpochDay()

/** "Final", "Semifinals"… counted from the end; Swiss rounds and big early rounds are numbered. */
fun Resources.roundName(t: Tournament, stage: Stage, round: Int): String {
    if (stage == Stage.SWISS) return getString(R.string.round_n, round)
    val prefix = if (t.format == Format.SWISS) getString(R.string.top_cut_prefix) + " · " else ""
    return prefix + when (t.eliminationRounds - round) {
        0 -> getString(R.string.round_final)
        1 -> getString(R.string.round_semifinals)
        2 -> getString(R.string.round_quarterfinals)
        3 -> getString(R.string.round_of_16)
        else -> getString(R.string.round_n, round)
    }
}

fun Resources.roundName(t: Tournament, m: Match): String = roundName(t, m.stage, m.round)

@Composable
fun roundName(t: Tournament, stage: Stage, round: Int): String = LocalResources.current.roundName(t, stage, round)

/** "Pepe beat Luis 2-1" / "Pepe and Luis drew 1-1". */
fun Resources.resultSentence(t: Tournament, m: Match): String? {
    val a = t.player(m.a)?.name ?: return null
    val b = t.player(m.b)?.name ?: return null
    if (m.draw) return getString(R.string.result_draw_sentence, a, b, m.winsA, m.winsB)
    return when (m.winner(t.bestOf)) {
        m.a -> getString(R.string.result_sentence, a, b, m.winsA, m.winsB)
        m.b -> getString(R.string.result_sentence, b, a, m.winsB, m.winsA)
        else -> null
    }
}

fun Resources.bestOfLabel(bestOf: Int): String = if (bestOf ==
    1
) {
    getString(R.string.best_of_one)
} else {
    getString(R.string.best_of_n, bestOf)
}
