package com.jorgelillo.core.screenshottesting

import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalWindowInfo
import androidx.compose.ui.platform.WindowInfo
import androidx.compose.ui.test.junit4.ComposeContentTestRule
import androidx.compose.ui.test.junit4.StateRestorationTester
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.IntSize
import androidx.compose.ui.unit.dp

/** The screens of a foldable phone, as `@Config` qualifiers: the shapes Play wants every app to fit. */
object FoldableQualifiers {
    /** Unfolded, a square inner screen (1:1). */
    const val INNER_SQUARE = "w864dp-h864dp-xhdpi"

    /** Unfolded, a 4:3 inner screen, sideways as it opens. */
    const val INNER_WIDE = "w977dp-h733dp-land-xhdpi"

    /** Folded, the short outer screen (10:16). */
    const val OUTER = "w420dp-h672dp-port-xhdpi"
    const val OUTER_SIDEWAYS = "w672dp-h420dp-land-xhdpi"
}

/** The same screens as window sizes, for [FoldTester]. */
object FoldableSizes {
    val InnerSquare = DpSize(864.dp, 864.dp)
    val Outer = DpSize(420.dp, 672.dp)
    val OuterSideways = DpSize(672.dp, 420.dp)
}

/**
 * Folds, unfolds and turns the phone under a composable: the activity is recreated with its saved state
 * and the layouts see a window of the new size. What was scrolled, typed or open must still be.
 */
class FoldTester(compose: ComposeContentTestRule, size: DpSize = FoldableSizes.Outer) {
    private val restoration = StateRestorationTester(compose)
    private var shown by mutableStateOf(size)

    fun setContent(content: @Composable () -> Unit) = restoration.setContent {
        val window = LocalWindowInfo.current
        val pixels = with(LocalDensity.current) { pixels(shown) }
        CompositionLocalProvider(
            LocalWindowInfo provides object : WindowInfo by window {
                override val containerSize = pixels
            },
            content = content
        )
    }

    fun to(size: DpSize) {
        shown = size
        restoration.emulateSavedInstanceStateRestore()
    }

    private fun Density.pixels(size: DpSize) = IntSize(size.width.roundToPx(), size.height.roundToPx())
}
