package com.jorgelillo.whoslying.ui.screens

import androidx.annotation.DrawableRes
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.jorgelillo.core.designsystem.avatarInitial
import com.jorgelillo.whoslying.R
import com.jorgelillo.whoslying.domain.Role
import com.jorgelillo.whoslying.domain.WordPack
import com.jorgelillo.whoslying.ui.theme.Neon

/** The illustrations drawn by tools/art/illustrations.py, by what they show. */
internal object Art {
    private val packs = mapOf(
        "food" to R.drawable.pack_food,
        "places" to R.drawable.pack_places,
        "animals" to R.drawable.pack_animals,
        "home" to R.drawable.pack_home,
        "jobs" to R.drawable.pack_jobs,
        "sports" to R.drawable.pack_sports,
        "football" to R.drawable.pack_football,
        "movies" to R.drawable.pack_movies,
        "famous" to R.drawable.pack_famous,
        "characters" to R.drawable.pack_characters,
        "music" to R.drawable.pack_music,
        "brands" to R.drawable.pack_brands,
        "body" to R.drawable.pack_body,
        "school" to R.drawable.pack_school,
        "fantasy" to R.drawable.pack_fantasy,
        "tech" to R.drawable.pack_tech,
        "transport" to R.drawable.pack_transport,
        "fashion" to R.drawable.pack_fashion,
        "summer" to R.drawable.pack_summer,
        "games" to R.drawable.pack_games,
        "parties" to R.drawable.pack_parties
    )

    /** A built-in pack's tile art; null for the group's own packs (they keep their emoji). */
    @DrawableRes
    fun pack(pack: WordPack): Int? = if (pack.custom) null else packs[pack.id]

    /** The portrait on a card whose holder knows their role. */
    @DrawableRes
    fun role(role: Role): Int = when (role) {
        Role.CIVILIAN -> R.drawable.role_civilian
        Role.IMPOSTOR -> R.drawable.role_impostor
        Role.JOURNALIST -> R.drawable.role_journalist
    }
}

/** A decorative illustration (the text beside it carries the meaning). */
@Composable
internal fun Illustration(@DrawableRes id: Int, size: Dp, modifier: Modifier = Modifier) {
    Image(
        painterResource(id),
        contentDescription = null,
        contentScale = ContentScale.Fit,
        modifier = modifier.size(size)
    )
}

/** Soft circle of light behind a pack or mode illustration. */
internal fun glow(color: Color) = Brush.radialGradient(listOf(color.copy(alpha = 0.55f), color.copy(alpha = 0f)))

/** Two-stop gradients for the players' discs, by seat; white text passes 4.5:1 on both ends. */
private val avatarGradients = listOf(
    Color(0xFFD63A1F) to Color(0xFFA3122C),
    Color(0xFF2563EB) to Color(0xFF1E40AF),
    Color(0xFF15803D) to Color(0xFF0F5F33),
    Color(0xFF7C3AED) to Color(0xFF5B21B6),
    Color(0xFFC2410C) to Color(0xFF9A3412),
    Color(0xFF0F766E) to Color(0xFF115E59),
    Color(0xFFDB2777) to Color(0xFF9D174D),
    Color(0xFF0369A1) to Color(0xFF075985)
)

/** The winner's disc: gold, so it stands out on the red podium whatever their seat's colour. */
private val championGradient = Color(0xFFFFD66B) to Color(0xFFF2A516)

/** A player's disc: their seat's gradient and the first letter of their name in white. */
@Composable
internal fun InitialAvatar(
    name: String,
    seat: Int,
    size: Dp,
    modifier: Modifier = Modifier,
    ring: Color? = null,
    champion: Boolean = false
) {
    val (top, bottom) = if (champion) {
        championGradient
    } else {
        avatarGradients[
            seat.coerceAtLeast(
                0
            ) % avatarGradients.size
        ]
    }
    Box(
        modifier
            .size(size)
            .clip(CircleShape)
            .background(Brush.linearGradient(listOf(top, bottom)))
            .then(if (ring != null) Modifier.border(size / 16, ring, CircleShape) else Modifier),
        contentAlignment = Alignment.Center
    ) {
        Text(
            avatarInitial(name),
            color = if (champion) Neon.OnFill else Color.White,
            fontSize = (size.value * 0.45f).sp,
            fontWeight = FontWeight.Black
        )
    }
}
