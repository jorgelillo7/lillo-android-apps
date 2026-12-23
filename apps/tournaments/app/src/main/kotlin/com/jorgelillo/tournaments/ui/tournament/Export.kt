package com.jorgelillo.tournaments.ui.tournament

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.text.TextPaint
import android.text.TextUtils
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toArgb
import androidx.core.graphics.createBitmap
import com.jorgelillo.core.platform.shareFile
import com.jorgelillo.core.platform.shareImage
import com.jorgelillo.core.platform.sharedCacheFile
import com.jorgelillo.tournaments.R
import com.jorgelillo.tournaments.domain.BracketLayout
import com.jorgelillo.tournaments.domain.Format
import com.jorgelillo.tournaments.domain.Stage
import com.jorgelillo.tournaments.domain.Standings
import com.jorgelillo.tournaments.domain.Stats
import com.jorgelillo.tournaments.domain.Swiss
import com.jorgelillo.tournaments.domain.Tournament
import com.jorgelillo.tournaments.ui.formatDay
import com.jorgelillo.tournaments.ui.roundName
import com.jorgelillo.tournaments.ui.theme.ArenaNight

private const val MARGIN = 48f
private const val TITLE_H = 150f
private const val MAX_SIDE = 4096f

/**
 * The bracket, the Swiss table or, with a top cut, one over the other, as a PNG to the share sheet. A big
 * bracket is a multi-megapixel bitmap, so it is drawn and encoded off the main thread.
 */
suspend fun shareImage(context: Context, t: Tournament) {
    context.shareImage("tournament.png", subject = t.name) {
        when {
            t.eliminationRounds == 0 -> standingsBitmap(context, t)
            else -> bracketBitmap(context, t)
        }
    }
}

fun shareCsv(context: Context, t: Tournament) {
    val file = context.sharedCacheFile("tournament.csv")
    file.writeText(Stats.csv(t) { context.resources.roundName(t, it) })
    context.shareFile(file, "text/csv", subject = t.name)
}

private fun paint(color: Color, size: Float, bold: Boolean = false) = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
    this.color = color.toArgb()
    textSize = size
    typeface = if (bold) Typeface.DEFAULT_BOLD else Typeface.DEFAULT
}

private fun Canvas.text(s: String, x: Float, y: Float, p: TextPaint, maxWidth: Float) =
    drawText(TextUtils.ellipsize(s, p, maxWidth, TextUtils.TruncateAt.END).toString(), x, y, p)

/** The header's gold lines, and the height each takes. */
private const val GOLD_SIZE = 32f
private const val GOLD_LINE = 42f

/** Everyone who shares the title, in as many lines as [width] asks for; none when nobody shares one. */
private fun sharedTitleLines(context: Context, t: Tournament, width: Float): List<String> {
    if (t.champions.size < 2) return emptyList()
    val names = t.champions.map { t.player(it)?.name.orEmpty() }
    val paint = paint(ArenaNight.Gold, GOLD_SIZE, bold = true)
    val lines = mutableListOf("🏆 " + context.getString(R.string.champions_label) + ":")
    names.forEachIndexed { i, name ->
        val piece = if (i < names.lastIndex) "$name," else name
        val longer = lines.last() + " " + piece
        if (paint.measureText(longer) <= width - 2 * MARGIN) lines[lines.lastIndex] = longer else lines += piece
    }
    return lines
}

/** The header's height: [TITLE_H], and more for a shared title ([sharedTitleLines]). */
private fun titleHeight(context: Context, t: Tournament, width: Float) =
    TITLE_H + sharedTitleLines(context, t, width).size * GOLD_LINE

/** Background, title, subtitle and (when decided) the champion or champions; returns the canvas. */
private fun frame(context: Context, t: Tournament, width: Float, height: Float): Pair<Bitmap, Canvas> {
    val bitmap = createBitmap(width.toInt(), height.toInt())
    val canvas = Canvas(bitmap)
    canvas.drawRect(
        0f,
        0f,
        width,
        height,
        Paint().apply {
            shader =
                LinearGradient(
                    0f,
                    0f,
                    0f,
                    height,
                    ArenaNight.InkTop.toArgb(),
                    ArenaNight.Ink.toArgb(),
                    Shader.TileMode.CLAMP
                )
        }
    )
    canvas.text(t.name, MARGIN, MARGIN + 52, paint(ArenaNight.Cream, 56f, bold = true), width - 2 * MARGIN)
    val subtitle = listOf(t.game, formatDay(t.epochDay)).filter { it.isNotBlank() }.joinToString(" · ")
    val champion = t.player(t.champion)?.let { "🏆 " + context.getString(R.string.champion_label) + ": " + it.name }
    val gold = paint(ArenaNight.Gold, GOLD_SIZE, bold = true)
    canvas.text(
        listOfNotNull(subtitle, champion).joinToString("   "),
        MARGIN,
        MARGIN + 100,
        gold,
        width - 2 * MARGIN
    )
    sharedTitleLines(context, t, width).forEachIndexed { i, line ->
        canvas.text(line, MARGIN, MARGIN + 100 + (i + 1) * GOLD_LINE, gold, width - 2 * MARGIN)
    }
    canvas.text(
        context.getString(R.string.app_name),
        MARGIN,
        height - 22,
        paint(ArenaNight.Muted, 24f),
        width - 2 * MARGIN
    )
    return bitmap to canvas
}

private fun bracketBitmap(context: Context, t: Tournament): Bitmap {
    val grid = BracketLayout.of(t.eliminationRounds)
    var g = BracketGeometry(cardW = 280f, cardH = 112f, pitch = 140f, gap = 52f, header = 48f)
    // Huge brackets are scaled down so the PNG stays shareable.
    val scale = minOf(1f, MAX_SIDE / (g.width(grid) + 2 * MARGIN), MAX_SIDE / (g.height(grid) + TITLE_H + 2 * MARGIN))
    g = BracketGeometry(g.cardW * scale, g.cardH * scale, g.pitch * scale, g.gap * scale, g.header * scale)
    val width = maxOf(g.width(grid) + 2 * MARGIN, 1080f)
    // A top cut's picture keeps the Swiss table that led to it, under the bracket.
    val table = if (t.format == Format.SWISS) TABLE_TITLE_H + tableHeight(t) + MARGIN else 0f
    val bracketBottom = g.height(grid) + TITLE_H + 2 * MARGIN
    val height = bracketBottom + table + 30
    val (bitmap, canvas) = frame(context, t, width, height)
    val left = (width - g.width(grid)) / 2
    val top = TITLE_H + MARGIN
    if (table > 0f) {
        val title = context.getString(R.string.tab_standings)
        canvas.text(title, MARGIN, bracketBottom + 40, paint(ArenaNight.Gold, 40f, bold = true), width - 2 * MARGIN)
        drawTable(context, canvas, t, bracketBottom + TABLE_TITLE_H, width)
    }
    canvas.translate(left, top)

    val champion = t.champion
    val path = champion?.let { BracketLayout.pathOf(t, it).map { m -> m.round to m.slot }.toSet() }.orEmpty()
    val line = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeCap = Paint.Cap.ROUND
        strokeJoin = Paint.Join.ROUND
    }
    grid.cells.forEach { cell ->
        val points = g.connector(grid, cell) ?: return@forEach
        val m = t.round(Stage.ELIMINATION, cell.round).getOrNull(cell.slot)
        val won = m != null && !m.isBye && m.winner(t.bestOf) != null
        line.color = (if (won) ArenaNight.Gold else ArenaNight.Faint).toArgb()
        line.strokeWidth = (
            if ((cell.round to cell.slot) in path) {
                10f
            } else if (won) {
                6f
            } else {
                3f
            }
            ) * scale
        val p = android.graphics.Path().apply {
            moveTo(points[0].x, points[0].y)
            points.drop(1).forEach { lineTo(it.x, it.y) }
        }
        canvas.drawPath(p, line)
    }
    val header = paint(ArenaNight.Gold, 26f * scale, bold = true).apply { textAlign = Paint.Align.CENTER }
    grid.cells.distinctBy { it.column }.forEach { cell ->
        canvas.drawText(
            context.resources.roundName(t, Stage.ELIMINATION, cell.round),
            g.x(cell) + g.cardW / 2,
            30f * scale,
            header
        )
    }
    val card = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = ArenaNight.Raised.toArgb() }
    val border = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeWidth = 2f
    }
    grid.cells.forEach { cell ->
        val m = t.round(Stage.ELIMINATION, cell.round).getOrNull(cell.slot) ?: return@forEach
        val x = g.x(cell)
        val y = g.y(cell)
        val rect = RectF(x, y, x + g.cardW, y + g.cardH)
        canvas.drawRoundRect(rect, 18f * scale, 18f * scale, card)
        val winner = m.winner(t.bestOf)
        val done = winner != null && !m.isBye
        border.color =
            (if (cell.side == BracketLayout.Side.CENTER && done) ArenaNight.Gold else ArenaNight.Faint).toArgb()
        canvas.drawRoundRect(rect, 18f * scale, 18f * scale, border)
        val rows = if (m.isBye && m.round == 1) {
            listOf(
                Triple(t.player(m.a ?: m.b)?.name, null, false),
                Triple(context.getString(R.string.bracket_bye), null, false)
            )
        } else {
            listOf(
                Triple(
                    t.player(m.a)?.name,
                    m.winsA.takeIf {
                        done
                    },
                    done && winner == m.a
                ),
                Triple(
                    t.player(m.b)?.name,
                    m.winsB.takeIf { done },
                    done && winner == m.b
                )
            )
        }
        rows.forEachIndexed { i, (name, score, won) ->
            val baseline = y + g.cardH / 2 * i + g.cardH / 4 + 10f * scale
            val p = paint(
                if (won) {
                    ArenaNight.Gold
                } else if (name == null || done) {
                    ArenaNight.Muted
                } else {
                    ArenaNight.Cream
                },
                28f * scale,
                bold = won
            )
            canvas.text(name ?: "—", x + 16f * scale, baseline, p, g.cardW - 64f * scale)
            if (score != null) {
                val sp = paint(if (won) ArenaNight.Gold else ArenaNight.Muted, 30f * scale, bold = true).apply {
                    textAlign =
                        Paint.Align.RIGHT
                }
                canvas.drawText("$score", x + g.cardW - 16f * scale, baseline, sp)
            }
        }
    }
    return bitmap
}

private fun standingsBitmap(context: Context, t: Tournament): Bitmap {
    val width = 1080f
    val titleH = titleHeight(context, t, width)
    val (bitmap, canvas) = frame(context, t, width, titleH + 2 * MARGIN + tableHeight(t) + 30)
    drawTable(context, canvas, t, titleH + MARGIN, width)
    return bitmap
}

private const val ROW_H = 64f
private const val TABLE_TITLE_H = 70f

private fun tableHeight(t: Tournament) = 60 + t.players.size * ROW_H

/** The Swiss table from [top] down: place, name (who left, marked), points and record; a gold line under the cut. */
private fun drawTable(context: Context, canvas: Canvas, t: Tournament, top: Float, width: Float) {
    val rows = Standings.of(t)
    val places = Standings.places(t, rows)
    val cutRow = Swiss.cutRow(t, rows)
    var y = top + 40
    val head = paint(ArenaNight.Muted, 26f)
    canvas.drawText(context.getString(R.string.standings_player), MARGIN + 70, y, head)
    canvas.drawText(context.getString(R.string.standings_points), width - MARGIN - 300, y, head)
    canvas.drawText(context.getString(R.string.standings_record), width - MARGIN - 160, y, head)
    rows.forEachIndexed { i, s ->
        y += ROW_H
        // With a cut the bracket says who won: the table's leader is only its first seed.
        val gold = places[i] == 1 && s.points > 0 && t.eliminationRounds == 0
        val left = s.player in t.dropped
        val colour = when {
            gold -> ArenaNight.Gold
            left -> ArenaNight.Muted
            else -> ArenaNight.Cream
        }
        val p = paint(colour, 32f, bold = gold)
        val name = t.player(s.player)?.name.orEmpty() +
            if (left) " · " + context.getString(R.string.standings_left) else ""
        canvas.drawText("${places[i]}", MARGIN, y, paint(ArenaNight.Muted, 32f, bold = true))
        canvas.text(name, MARGIN + 70, y, p, width - 2 * MARGIN - 400)
        canvas.drawText("${s.points}", width - MARGIN - 300, y, paint(ArenaNight.Cream, 32f, bold = true))
        canvas.drawText("${s.wins}-${s.draws}-${s.losses}", width - MARGIN - 160, y, paint(ArenaNight.Cream, 32f))
        if (i == cutRow) {
            canvas.drawRect(MARGIN, y + 20, width - MARGIN, y + 23, Paint().apply { color = ArenaNight.Gold.toArgb() })
        }
    }
}
