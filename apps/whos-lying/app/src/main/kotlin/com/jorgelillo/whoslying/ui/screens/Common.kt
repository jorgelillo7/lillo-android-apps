package com.jorgelillo.whoslying.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.jorgelillo.core.designsystem.LilloBigButton
import com.jorgelillo.core.designsystem.LilloColors
import com.jorgelillo.core.designsystem.LilloPage
import com.jorgelillo.whoslying.R
import com.jorgelillo.whoslying.ui.theme.Neon

/** Discs behind the players' faces, by seat. */
val avatarColors = listOf(
    Color(0xFFFFB86B),
    Color(0xFF6AE7D0),
    Color(0xFFFFA3C8),
    Color(0xFFAEB8FF),
    Color(0xFFFFE29A)
)

/** A player's illustrated avatar (by position in [players]). */
@Composable
internal fun Avatar(
    player: String,
    players: List<String>,
    size: Dp,
    modifier: Modifier = Modifier,
    ring: Color? = null
) = AvatarImage(players.indexOf(player), size, modifier, ring)

/** Big emoji used as illustration (no image assets needed). */
@Composable
internal fun Emoji(value: String, modifier: Modifier = Modifier, size: Int = 72) {
    Box(modifier, contentAlignment = Alignment.Center) { Text(value, fontSize = size.sp) }
}
