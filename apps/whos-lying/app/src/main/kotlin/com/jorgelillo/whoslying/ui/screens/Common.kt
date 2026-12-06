package com.jorgelillo.whoslying.ui.screens

import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.Dp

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
