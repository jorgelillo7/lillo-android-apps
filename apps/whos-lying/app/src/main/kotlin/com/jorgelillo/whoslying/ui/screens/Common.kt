package com.jorgelillo.whoslying.ui.screens

import android.icu.text.BreakIterator
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.Dp
import com.jorgelillo.core.designsystem.avatarInitial
import com.jorgelillo.whoslying.domain.PackShare

/** A player's disc with their initial, coloured by their position in [players]. */
@Composable
internal fun Avatar(
    player: String,
    players: List<String>,
    size: Dp,
    modifier: Modifier = Modifier,
    ring: Color? = null,
    champion: Boolean = false
) = InitialAvatar(player, players.indexOf(player), size, modifier, ring, champion)

/** This text cut to [max] characters as it is typed or pasted, never through an emoji. */
internal fun String.capped(max: Int): String = when {
    length <= max -> this
    this[max - 1].isHighSurrogate() -> take(max - 1)
    else -> take(max)
}

/** The emoji of a pack whose owner picked none. */
internal const val DEFAULT_PACK_EMOJI = "📝"

/**
 * For a field that holds one emoji: what was just typed or pasted next to [before], or over it, takes its
 * place. Whole characters only, as a reader sees them: 👩 and 👩🏽‍🏫 are two, not one inside the other. Empty
 * once deleted; [before] stays when the new one is longer than a pack may carry.
 */
internal fun newestCharacter(typed: String, before: String): String {
    val characters = typed.characters().filter { it.isNotBlank() }
    if (characters.isEmpty()) return ""
    val newest = (characters - before).firstOrNull() ?: before
    return avatarInitial(newest).takeIf { it.length <= PackShare.MAX_EMOJI } ?: before
}

/** This text split where a reader would: an emoji made of several code points is one. */
private fun String.characters(): List<String> {
    val breaks = BreakIterator.getCharacterInstance().also { it.setText(this) }
    return generateSequence(breaks.first() to breaks.next()) { (_, end) -> end to breaks.next() }
        .takeWhile { (_, end) -> end != BreakIterator.DONE }
        .map { (start, end) -> substring(start, end) }
        .toList()
}
