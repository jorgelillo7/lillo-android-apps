package com.jorgelillo.whoslying.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.ReadOnlyComposable
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.luminance
import com.jorgelillo.core.designsystem.LilloPalette
import com.jorgelillo.core.designsystem.LilloStyle
import com.jorgelillo.core.designsystem.LilloTheme

/**
 * "Sunset": a warm orange-to-red brand on a navy night; turquoise for the word, pink for impostors,
 * amber for hints. Menus are cream by day and navy by night; the round itself plays on vivid
 * stages (reveal, vote, results) that look the same in both, inside [NightStage].
 */
object Neon {
    /** Dark ink for text and icons on the bright fills (Go, turquoise, amber). */
    val OnFill = Color(0xFF0B1030)

    /** The brand fill: Play, selection; white text on it (4.7:1). */
    val Brand = Color(0xFFD63A1F)
    val Turquoise = Color(0xFF00E0B8)
    val Pink = Color(0xFFFF4D94)
    val Amber = Color(0xFFFFC94D)

    /** "Go" actions: hide the card, vote, next round. */
    val Go = Color(0xFF00D26A)

    /** The warm gradient of the home summary and the brand surfaces, white text on top. */
    val Hero = listOf(Color(0xFFC2410C), Color(0xFFB0122F))

    /** Confetti and fireworks. */
    val Confetti = listOf(Amber, Pink, Turquoise, Color.White, Color(0xFFFF8A3D), Color(0xFF7CFF6B))

    // Stages. The light end of each gradient keeps white text at 4.5:1 or more and the amber text
    // tone at 4.5:1 (WCAG AA), checked by the accessibility checks in the screenshot tests.
    val RevealBackdrop = Brush.verticalGradient(listOf(Color(0xFFB8360F), Color(0xFFA3122C)))
    val CiviliansBackdrop = Brush.verticalGradient(listOf(Color(0xFF0A72D6), Color(0xFF2346E8)))
    val ImpostorsBackdrop = Brush.verticalGradient(listOf(Color(0xFFBE185D), Color(0xFF86198F)))
    val JournalistBackdrop = Brush.verticalGradient(listOf(Color(0xFFB45309), Color(0xFF92400E)))

    /** The pass-the-phone curtain: navy, so the warm stage frames it. */
    val Curtain = Brush.verticalGradient(listOf(Color(0xFF2A3380), Color(0xFF161C45)))

    /** Behind a role portrait: the role's colour glowing out of the navy. */
    fun roleGlow(role: Color) =
        Brush.radialGradient(listOf(role.copy(alpha = 0.85f), role.copy(alpha = 0.35f), Color(0xFF161C45)))

    private val look: NeonLook
        @Composable
        @ReadOnlyComposable
        get() = if (MaterialTheme.colorScheme.background.luminance() < 0.5f) NeonLook.Dark else NeonLook.Light

    /** The page background colour. */
    val Night: Color
        @Composable @ReadOnlyComposable
        get() = look.night
    val Card: Color
        @Composable @ReadOnlyComposable
        get() = look.card
    val CardHigh: Color
        @Composable @ReadOnlyComposable
        get() = look.cardHigh
    val Ink: Color
        @Composable @ReadOnlyComposable
        get() = look.ink
    val Muted: Color
        @Composable @ReadOnlyComposable
        get() = look.muted

    // Text tones of the accents, ≥ 4.5:1 on this look's cards and background.
    val BrandText: Color
        @Composable @ReadOnlyComposable
        get() = look.brandText
    val TurquoiseText: Color
        @Composable @ReadOnlyComposable
        get() = look.turquoiseText
    val PinkText: Color
        @Composable @ReadOnlyComposable
        get() = look.pinkText
    val AmberText: Color
        @Composable @ReadOnlyComposable
        get() = look.amberText
}

private data class NeonLook(
    val night: Color,
    val card: Color,
    val cardHigh: Color,
    val ink: Color,
    val muted: Color,
    val brandText: Color,
    val turquoiseText: Color,
    val pinkText: Color,
    val amberText: Color
) {
    companion object {
        val Light = NeonLook(
            night = Color(0xFFFFF6EE),
            card = Color.White,
            cardHigh = Color(0xFFFFE9D9),
            ink = Color(0xFF121735),
            muted = Color(0xFF5A6082),
            brandText = Color(0xFFB4380F),
            turquoiseText = Color(0xFF006B5A),
            pinkText = Color(0xFFB0124F),
            amberText = Color(0xFF7F4C00)
        )
        val Dark = NeonLook(
            night = Color(0xFF0B1030),
            card = Color(0xFF161C45),
            cardHigh = Color(0xFF212A5C),
            ink = Color(0xFFF2F0FF),
            muted = Color(0xFFAEB3D9),
            brandText = Color(0xFFFF9A4D),
            turquoiseText = Color(0xFF6AE7D0),
            pinkText = Color(0xFFFFA3C8),
            amberText = Color(0xFFFFE29A)
        )
    }
}

val NeonLight = LilloStyle(
    lightColorScheme(
        // Text-safe tones: Material draws dialog and sheet buttons in primary; fills use LilloPalette.brand.
        primary = NeonLook.Light.brandText,
        onPrimary = Color.White,
        secondary = Color(0xFF00806B),
        onSecondary = Color.White,
        tertiary = Color(0xFFD81B60),
        background = NeonLook.Light.night,
        onBackground = NeonLook.Light.ink,
        surface = NeonLook.Light.night,
        onSurface = NeonLook.Light.ink,
        onSurfaceVariant = NeonLook.Light.muted,
        surfaceContainerLow = NeonLook.Light.card,
        surfaceContainer = NeonLook.Light.card,
        surfaceContainerHigh = NeonLook.Light.cardHigh,
        surfaceContainerHighest = NeonLook.Light.cardHigh,
        outline = Color(0x55121735),
        error = Color(0xFFB0124F)
    ),
    LilloPalette(
        background = Brush.verticalGradient(listOf(Color(0xFFFFE3CC), NeonLook.Light.night, NeonLook.Light.night)),
        hero = Neon.Hero,
        brand = Neon.Brand,
        onBrand = Color.White,
        accentText = NeonLook.Light.brandText
    )
)

val NeonDark = LilloStyle(
    darkColorScheme(
        primary = NeonLook.Dark.brandText,
        onPrimary = Neon.OnFill,
        secondary = Neon.Turquoise,
        onSecondary = Neon.OnFill,
        tertiary = Neon.Pink,
        background = NeonLook.Dark.night,
        onBackground = NeonLook.Dark.ink,
        surface = NeonLook.Dark.night,
        onSurface = NeonLook.Dark.ink,
        onSurfaceVariant = NeonLook.Dark.muted,
        surfaceContainerLow = NeonLook.Dark.card,
        surfaceContainer = NeonLook.Dark.card,
        surfaceContainerHigh = NeonLook.Dark.cardHigh,
        surfaceContainerHighest = NeonLook.Dark.cardHigh,
        outline = Color(0x559AA2D6),
        error = Neon.Pink
    ),
    LilloPalette(
        background = Brush.verticalGradient(listOf(Color(0xFF1D2466), NeonLook.Dark.night, NeonLook.Dark.night)),
        hero = Neon.Hero,
        brand = Neon.Brand,
        onBrand = Color.White,
        accentText = NeonLook.Dark.brandText
    )
)

/**
 * The round's vivid stages (reveal, debate, vote, results, ranking) look the same by day and by
 * night: their colours and text tones are the night ones whatever the phone's setting.
 */
@Composable
internal fun NightStage(content: @Composable () -> Unit) = LilloTheme(NeonDark, content)
