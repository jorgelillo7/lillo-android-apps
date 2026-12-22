package com.jorgelillo.slipper.ui.game

import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.lerp
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.platform.LocalContext
import com.jorgelillo.slipper.domain.KidSkin
import com.jorgelillo.slipper.domain.SlipperSkin
import com.jorgelillo.slipper.domain.Sprite
import com.jorgelillo.slipper.domain.Sprites
import com.jorgelillo.slipper.ui.theme.Kitchen
import com.jorgelillo.slipper.ui.theme.KitchenLook

/**
 * A sprite as horizontal runs of one colour: a few dozen rectangles to draw instead of every pixel.
 * [recolor] maps ARGB colours (a slipper skin repaints the slipper).
 */
internal class PixelSprite(sprite: Sprite, recolor: (Int) -> Int = { it }) {
    val width = sprite.width
    val height = sprite.height
    private val runs: List<Run>

    private class Run(val x: Int, val y: Int, val length: Int, val color: Color)

    init {
        val out = mutableListOf<Run>()
        for (y in 0 until sprite.height) {
            var x = 0
            while (x < sprite.width) {
                val argb = sprite[x, y]
                var end = x
                while (end < sprite.width && sprite[end, y] == argb) end++
                if (argb != 0) out += Run(x, y, end - x, Color(recolor(argb)))
                x = end
            }
        }
        runs = out
    }

    /**
     * Draws it with its bottom-left corner at ([left], [bottom]), each pixel [pixel] px wide and
     * [pixelY] px tall (a squash on landing), at [alpha], mixed [tintAmount] of the way to [tint].
     */
    fun draw(
        scope: DrawScope,
        left: Float,
        bottom: Float,
        pixel: Float,
        pixelY: Float = pixel,
        alpha: Float = 1f,
        tint: Color = Color.Unspecified,
        tintAmount: Float = 0f
    ) {
        val top = bottom - height * pixelY
        // A fraction of a pixel more on each rectangle: no hairline seams between runs.
        for (r in runs) {
            scope.drawRect(
                if (tintAmount > 0f && tint != Color.Unspecified) lerp(r.color, tint, tintAmount) else r.color,
                Offset(left + r.x * pixel, top + r.y * pixelY),
                Size(r.length * pixel + 0.6f, pixelY + 0.6f),
                alpha = alpha
            )
        }
    }
}

/** Every sprite of assets/sprites.txt, ready to draw, and the slipper in every skin. */
internal class GameSprites(all: Map<String, Sprite>) {
    private val sprites = all.mapValues { PixelSprite(it.value) }
    private val slippers = SlipperSkin.entries.associateWith { skin ->
        val colors = SkinColors.getValue(skin)
        PixelSprite(all.getValue("slipper")) { argb -> colors[argb] ?: argb }
    }

    private val kids = KidSkin.entries.associateWith { skin ->
        val colors = OutfitColors.getValue(skin)
        all.filterKeys { it.startsWith("kid_") }.mapValues { (_, sprite) ->
            PixelSprite(sprite) { argb -> colors[argb] ?: argb }
        }
    }

    operator fun get(name: String): PixelSprite = sprites.getValue(name)

    /** A frame of the kid ("kid_run_1") in [skin]'s outfit. */
    fun kid(frame: String, skin: KidSkin): PixelSprite = kids.getValue(skin).getValue(frame)

    /** Wall decoration in [look]: the windows show that look's sky. */
    fun scenery(name: String, look: KitchenLook): PixelSprite =
        if (name == "window") windows.getValue(look) else get(name)

    private val windows = listOf(Kitchen.Day, Kitchen.Night).associateWith { look ->
        val sky = look.sky.toArgb()
        PixelSprite(all.getValue("window")) { argb -> if (argb == SKY) sky else argb }
    }

    fun slipper(skin: SlipperSkin): PixelSprite = slippers.getValue(skin)
}

/** The window's sky in assets/sprites.txt (palette U), repainted per look. */
private const val SKY = 0xFF9FD3F0.toInt()

/** The slipper's red, its shadow, its shine and the strap, repainted per skin. */
private const val RED = 0xFFE5465A.toInt()
private const val RED_SHINE = 0xFFF59AA6.toInt()
private const val RED_SHADOW = 0xFFB02E44.toInt()
private const val STRAP = 0xFFF7BE3C.toInt()

private val SkinColors: Map<SlipperSkin, Map<Int, Int>> = mapOf(
    SlipperSkin.CLASSIC to emptyMap(),
    SlipperSkin.CHECKED to
        mapOf(
            RED to 0xFF6A7FB5.toInt(),
            RED_SHADOW to 0xFF3E4F80.toInt(),
            RED_SHINE to 0xFFA9B8DE.toInt(),
            STRAP to 0xFFE8E0D0.toInt()
        ),
    SlipperSkin.FLIP_FLOP to
        mapOf(
            RED to 0xFFF7BE3C.toInt(),
            RED_SHADOW to 0xFFC99A2E.toInt(),
            RED_SHINE to 0xFFFCE3A0.toInt(),
            STRAP to 0xFF4FA35A.toInt()
        ),
    SlipperSkin.BUNNY to
        mapOf(
            RED to 0xFFF4B6C8.toInt(),
            RED_SHADOW to 0xFFD98AA3.toInt(),
            RED_SHINE to 0xFFFFE4EC.toInt(),
            STRAP to 0xFFFFFFFF.toInt()
        )
)

/** The kid's shirt (two tones) and trousers (three) in assets/sprites.txt, repainted per outfit. */
private const val SHIRT = 0xFF3CAC48.toInt()
private const val SHIRT_SHADOW = 0xFF186844.toInt()
private const val TROUSERS = 0xFF4080B4.toInt()
private const val TROUSERS_SHADOW = 0xFF284878.toInt()
private const val TROUSERS_DARK = 0xFF182850.toInt()

private fun outfit(shirt: Long, shirtShadow: Long, trousers: Long, trousersShadow: Long, trousersDark: Long) = mapOf(
    SHIRT to shirt.toInt(),
    SHIRT_SHADOW to shirtShadow.toInt(),
    TROUSERS to trousers.toInt(),
    TROUSERS_SHADOW to trousersShadow.toInt(),
    TROUSERS_DARK to trousersDark.toInt()
)

private val OutfitColors: Map<KidSkin, Map<Int, Int>> = mapOf(
    KidSkin.CLASSIC to emptyMap(),
    KidSkin.PAJAMAS to outfit(0xFFB9A3E3, 0xFF8E74C4, 0xFFB9A3E3, 0xFF8E74C4, 0xFF6A528F),
    KidSkin.TRACKSUIT to outfit(0xFF3A4CA8, 0xFF26337A, 0xFF3A4CA8, 0xFF26337A, 0xFF1B2358),
    KidSkin.CARNIVAL to outfit(0xFFE5465A, 0xFFB02E44, 0xFFF7BE3C, 0xFFC99A2E, 0xFF8F6E1A)
)

/** Parsed once per process: every screen draws from the same sprites, and a run's first frame does not wait for them. */
private var loaded: GameSprites? = null

@Composable
internal fun rememberGameSprites(): GameSprites {
    val assets = LocalContext.current.assets
    return remember {
        loaded ?: GameSprites(Sprites.parse(assets.open("sprites.txt").bufferedReader().use { it.readText() }))
            .also { loaded = it }
    }
}
