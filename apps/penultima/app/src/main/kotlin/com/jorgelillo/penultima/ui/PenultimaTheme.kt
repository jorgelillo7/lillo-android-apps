package com.jorgelillo.penultima.ui

import androidx.compose.material3.darkColorScheme
import androidx.compose.ui.graphics.Color
import com.jorgelillo.core.designsystem.LilloStyle

// The page's own tokens (lillorepo, packages/penultima/DESIGN.md), by their names there.
internal val Barra = Color(0xFF1A1210)
internal val Tabla = Color(0xFF2A1D19)
internal val Crema = Color(0xFFFFF4E4)
internal val Corcho = Color(0xFFCDB9A6)
internal val Borde = Color(0xFF8B7567)
internal val Naranja = Color(0xFFFF9F1C)

/** The app's one look, dark like the page: the counter, cream text, the bottle cap's orange as the brand. */
val PenultimaStyle = LilloStyle(
    darkColorScheme(
        primary = Naranja,
        onPrimary = Barra,
        background = Barra,
        onBackground = Crema,
        surface = Tabla,
        onSurface = Crema,
        onSurfaceVariant = Corcho,
        surfaceContainerLow = Tabla,
        surfaceContainer = Tabla,
        outline = Borde,
        outlineVariant = Borde
    )
)
