package com.jorgelillo.slipper.ui.over

import android.content.Context
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Canvas
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asAndroidBitmap
import androidx.compose.ui.graphics.drawscope.CanvasDrawScope
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.clipRect
import androidx.compose.ui.graphics.drawscope.scale
import androidx.compose.ui.graphics.drawscope.translate
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.TextMeasurer
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.drawText
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.sp
import com.jorgelillo.core.platform.shareImage
import com.jorgelillo.slipper.R
import com.jorgelillo.slipper.domain.KidSkin
import com.jorgelillo.slipper.domain.SlipperSkin
import com.jorgelillo.slipper.ui.formatScore
import com.jorgelillo.slipper.ui.game.GameSprites
import com.jorgelillo.slipper.ui.game.drawScene
import com.jorgelillo.slipper.ui.home.PosterWorld
import com.jorgelillo.slipper.ui.home.streakLabel
import com.jorgelillo.slipper.ui.theme.Kitchen
import com.jorgelillo.slipper.ui.theme.KitchenLook
import java.time.LocalDate
import java.time.format.DateTimeFormatter
import java.time.format.FormatStyle

/** The picture's side in pixels: square, as chats show it whole. */
private const val CARD = 1080f

/** Its texts, already in the phone's language. */
internal class DailyCardTexts(
    val title: String,
    /** What the run was: the run of the day (and its streak) or a new record. */
    val occasion: String,
    val date: String,
    val score: String,
    val croquetas: String,
    val golden: String?
)

@Composable
internal fun dailyCardTexts(result: RunResult, day: Long) = DailyCardTexts(
    title = stringResource(R.string.app_name),
    occasion = if (result.daily) {
        stringResource(R.string.daily) + streakLabel(result.streak)
    } else {
        stringResource(R.string.new_record)
    },
    date = LocalDate.ofEpochDay(day).format(DateTimeFormatter.ofLocalizedDate(FormatStyle.LONG)),
    score = stringResource(R.string.your_score, formatScore(result.score)),
    croquetas = pluralStringResource(R.plurals.croquetas_count, result.croquetas, result.croquetas),
    golden = if (result.golden > 0) {
        pluralStringResource(R.plurals.golden_found, result.golden, result.golden)
    } else {
        null
    }
)

/**
 * The run of the day's result, or a record, as a picture for the group chat: the house with the kid mid-leap, the
 * game's name, the day, the score and the croquetas. [DailyCard] shows it; [shareDailyCard] sends it.
 */
private fun DrawScope.drawDailyCard(
    texts: DailyCardTexts,
    k: KitchenLook,
    sprites: GameSprites,
    text: TextMeasurer,
    skin: SlipperSkin,
    kidSkin: KidSkin
) {
    drawRect(k.background, size = Size(CARD, CARD))
    val margin = 48f
    val sceneH = 470f
    translate(margin, margin) {
        clipRect(0f, 0f, CARD - 2 * margin, sceneH) {
            drawSceneIn(Size(CARD - 2 * margin, sceneH), sprites, k, text, skin, kidSkin)
        }
    }
    var y = margin + sceneH + 36f
    fun line(s: String, size: Int, color: androidx.compose.ui.graphics.Color, weight: FontWeight, gap: Float) {
        val layout = text.measure(
            s,
            TextStyle(color = color, fontSize = size.sp, fontWeight = weight, textAlign = TextAlign.Center),
            density = Density(1f),
            constraints = androidx.compose.ui.unit.Constraints.fixedWidth((CARD - 2 * margin).toInt())
        )
        drawText(layout, topLeft = Offset(margin, y))
        y += layout.size.height + gap
    }
    line(texts.title, 64, k.shout, FontWeight.Black, 8f)
    line(texts.occasion + " · " + texts.date, 36, k.muted, FontWeight.Bold, 28f)
    // The score on a raised panel, the croquetas under it.
    val panelTop = y
    val panelH = CARD - margin - panelTop
    drawRoundRect(k.raised, Offset(margin, panelTop), Size(CARD - 2 * margin, panelH), CornerRadius(40f))
    y = panelTop + 28f
    line(texts.score, 88, k.ink, FontWeight.Black, 12f)
    line(listOfNotNull(texts.croquetas, texts.golden).joinToString(" · "), 40, k.greenText, FontWeight.Bold, 0f)
    val croqueta = sprites["croqueta"]
    val pixel = 64f / croqueta.width
    croqueta.draw(this, margin + 36f, panelTop + panelH - 30f, pixel)
    sprites["croqueta_gold"].draw(this, CARD - margin - 36f - 64f, panelTop + panelH - 30f, pixel)
}

/** The game's scene drawn into [area] at the current origin. */
private fun DrawScope.drawSceneIn(
    area: Size,
    sprites: GameSprites,
    k: KitchenLook,
    text: TextMeasurer,
    skin: SlipperSkin,
    kidSkin: KidSkin
) {
    val scope = this
    // drawScene sizes itself from the DrawScope; a nested scope gives it the area's size.
    CanvasDrawScope().draw(scope.drawContext.density, LayoutDirection.Ltr, scope.drawContext.canvas, area) {
        drawScene(PosterWorld, sprites, k, text, skin = skin, kidSkin = kidSkin, flashes = false)
    }
}

/** The picture, scaled to the width it is given. */
@Composable
internal fun DailyCard(
    texts: DailyCardTexts,
    sprites: GameSprites,
    skin: SlipperSkin,
    kidSkin: KidSkin,
    modifier: Modifier = Modifier
) {
    val text = rememberTextMeasurer()
    val k = Kitchen.look
    val description = texts.occasion + ", " + texts.date + ": " + texts.score + ", " + texts.croquetas
    Canvas(modifier.fillMaxWidth().aspectRatio(1f).semantics { contentDescription = description }) {
        scale(size.width / CARD, pivot = Offset.Zero) { drawDailyCard(texts, k, sprites, text, skin, kidSkin) }
    }
}

/** Paints the picture into a PNG, off the calling thread, then opens the share sheet with it and [message]. */
internal suspend fun shareDailyCard(
    context: Context,
    texts: DailyCardTexts,
    k: KitchenLook,
    sprites: GameSprites,
    text: TextMeasurer,
    skin: SlipperSkin,
    kidSkin: KidSkin,
    message: String
) = context.shareImage("slipper-run.png", text = message) {
    val image = ImageBitmap(CARD.toInt(), CARD.toInt())
    CanvasDrawScope().draw(Density(1f), LayoutDirection.Ltr, Canvas(image), Size(CARD, CARD)) {
        drawDailyCard(texts, k, sprites, text, skin, kidSkin)
    }
    image.asAndroidBitmap()
}
