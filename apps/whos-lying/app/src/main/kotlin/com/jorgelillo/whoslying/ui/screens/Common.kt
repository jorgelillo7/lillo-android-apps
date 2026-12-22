package com.jorgelillo.whoslying.ui.screens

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
 * For a field that holds one emoji: what was just typed next to [before] takes its place, whole. Empty
 * once deleted; [before] stays when the new one is longer than a pack may carry.
 */
internal fun newestCharacter(typed: String, before: String): String {
    val added = typed.removePrefix(before).ifBlank { typed }
    if (added.isBlank()) return ""
    return avatarInitial(added).takeIf { it.length <= PackShare.MAX_EMOJI } ?: before
}
