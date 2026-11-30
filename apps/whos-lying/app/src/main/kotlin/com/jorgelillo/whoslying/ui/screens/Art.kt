package com.jorgelillo.whoslying.ui.screens

import androidx.annotation.DrawableRes
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.jorgelillo.whoslying.R
import com.jorgelillo.whoslying.domain.Role
import com.jorgelillo.whoslying.domain.WordPack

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

    private val avatars = listOf(
        R.drawable.avatar_0,
        R.drawable.avatar_1,
        R.drawable.avatar_2,
        R.drawable.avatar_3,
        R.drawable.avatar_4,
        R.drawable.avatar_5,
        R.drawable.avatar_6,
        R.drawable.avatar_7,
        R.drawable.avatar_8,
        R.drawable.avatar_9
    )

    /** A built-in pack's tile art; null for the group's own packs (they keep their emoji). */
    @DrawableRes
    fun pack(pack: WordPack): Int? = if (pack.custom) null else packs[pack.id]

    @DrawableRes
    fun avatar(seat: Int): Int = avatars[seat.coerceAtLeast(0) % avatars.size]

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

/** A player's illustrated face, by their seat in the group, on a coloured disc. */
@Composable
internal fun AvatarImage(seat: Int, size: Dp, modifier: Modifier = Modifier, ring: Color? = null) {
    Box(
        modifier
            .size(size)
            .clip(CircleShape)
            .background(avatarColors[seat.coerceAtLeast(0) % avatarColors.size])
            .then(if (ring != null) Modifier.border(size / 16, ring, CircleShape) else Modifier),
        contentAlignment = Alignment.BottomCenter
    ) {
        Image(
            painterResource(Art.avatar(seat)),
            contentDescription = null,
            contentScale = ContentScale.Crop,
            alignment = Alignment.TopCenter,
            modifier = Modifier.fillMaxSize().padding(top = size / 12)
        )
    }
}
