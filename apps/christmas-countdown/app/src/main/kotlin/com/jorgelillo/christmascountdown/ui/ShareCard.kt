package com.jorgelillo.christmascountdown.ui

import android.content.Context
import android.content.res.Resources
import android.graphics.Bitmap
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Canvas
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asAndroidBitmap
import androidx.compose.ui.graphics.drawscope.CanvasDrawScope
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.scale
import androidx.compose.ui.res.imageResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.TextMeasurer
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.drawText
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.IntSize
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.sp
import com.jorgelillo.christmascountdown.R
import com.jorgelillo.christmascountdown.domain.CountdownState
import com.jorgelillo.christmascountdown.ui.theme.ChristmasColors
import com.jorgelillo.core.designsystem.LilloDisplayFamily
import com.jorgelillo.core.platform.shareImage
import kotlin.random.Random

/** The picture's side in pixels: square, as chats show it whole. */
private const val CARD = 1080f

/** What the shared picture says: a big [number] (none on Christmas Day) over its [line], and the app's [name]. */
internal class ShareCardTexts(val number: String?, val line: String, val name: String)

/** Days or sleeps by the mode on screen; hours once no whole day is left, rounded up as on the widget. */
internal fun shareCardTexts(resources: Resources, state: CountdownState, sleepsMode: Boolean): ShareCardTexts {
    val name = resources.getString(R.string.app_name)
    if (state !is CountdownState.Counting) {
        return ShareCardTexts(null, resources.getString(R.string.christmas_day_title), name)
    }
    val time = state.timeLeft
    val (count, plural) = when {
        sleepsMode -> state.sleeps.toInt() to R.plurals.share_card_sleeps
        time.days > 0 -> time.days.toInt() to R.plurals.share_card_days
        else -> (time.hours + if (time.minutes > 0 || time.seconds > 0) 1 else 0) to R.plurals.share_card_hours
    }
    return ShareCardTexts(count.toString(), resources.getQuantityString(plural, count), name)
}

/** The tree, the number and the app's name on the winter night, the same in both looks: it is a postcard. */
private fun DrawScope.drawShareCard(texts: ShareCardTexts, tree: ImageBitmap, text: TextMeasurer) {
    drawRect(Night, size = Size(CARD, CARD))
    val random = Random(SNOW_SEED)
    repeat(90) {
        val center = Offset(random.nextFloat() * CARD, random.nextFloat() * CARD)
        drawCircle(Color.White.copy(alpha = 0.25f + random.nextFloat() * 0.4f), 2f + random.nextFloat() * 6f, center)
    }
    val side = if (texts.number == null) 640 else 460
    drawImage(tree, dstOffset = IntOffset(((CARD - side) / 2).toInt(), 60), dstSize = IntSize(side, side))
    var y = 60f + side
    fun line(value: String, size: Int, color: Color, family: FontFamily?, gap: Float) {
        val layout = text.measure(
            value,
            TextStyle(
                color = color,
                fontSize = size.sp,
                fontFamily = family,
                fontWeight = FontWeight.Black,
                textAlign = TextAlign.Center
            ),
            overflow = TextOverflow.Ellipsis,
            maxLines = 2,
            density = Density(1f),
            constraints = Constraints.fixedWidth((CARD - 2 * MARGIN).toInt())
        )
        drawText(layout, topLeft = Offset(MARGIN, y))
        y += layout.size.height + gap
    }
    texts.number?.let { line(it, 250, Color.White, LilloDisplayFamily, -20f) }
    line(texts.line, if (texts.number == null) 96 else 68, ChristmasColors.Gold, LilloDisplayFamily, 0f)
    y = CARD - 90f
    line(texts.name, 36, Color.White.copy(alpha = 0.8f), null, 0f)
}

private const val MARGIN = 60f
private const val SNOW_SEED = 24
private val Night = Brush.verticalGradient(listOf(Color(0xFF4A0E1C), Color(0xFF2A1020), Color(0xFF0B1426)))

/** The picture, scaled to the width it is given. */
@Composable
internal fun ShareCard(texts: ShareCardTexts, modifier: Modifier = Modifier) {
    val tree = ImageBitmap.imageResource(R.drawable.art_tree)
    val text = rememberTextMeasurer()
    val description = listOfNotNull(texts.number, texts.line).joinToString(" ")
    Canvas(modifier.fillMaxWidth().aspectRatio(1f).semantics { contentDescription = description }) {
        scale(size.width / CARD, pivot = Offset.Zero) { drawShareCard(texts, tree, text) }
    }
}

/** Paints the picture off the main thread and opens the share sheet with it and [message]. */
internal suspend fun Context.shareCountdownCard(texts: ShareCardTexts, text: TextMeasurer, message: String) =
    shareImage("christmas.png", text = message) { shareCardBitmap(resources, texts, text) }

internal fun shareCardBitmap(resources: Resources, texts: ShareCardTexts, text: TextMeasurer): Bitmap {
    val image = ImageBitmap(CARD.toInt(), CARD.toInt())
    val tree = ImageBitmap.imageResource(resources, R.drawable.art_tree)
    CanvasDrawScope().draw(Density(1f), LayoutDirection.Ltr, Canvas(image), Size(CARD, CARD)) {
        drawShareCard(texts, tree, text)
    }
    return image.asAndroidBitmap()
}
