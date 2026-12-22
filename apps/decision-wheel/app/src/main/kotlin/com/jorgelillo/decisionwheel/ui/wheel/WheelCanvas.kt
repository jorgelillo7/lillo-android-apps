package com.jorgelillo.decisionwheel.ui.wheel

import androidx.compose.foundation.layout.Spacer
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawWithCache
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.drawText
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.jorgelillo.decisionwheel.domain.DecisionEngine
import com.jorgelillo.decisionwheel.domain.Segment
import com.jorgelillo.decisionwheel.ui.theme.WheelColors
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.sin

/**
 * Draws the wheel turned by [rotationDegrees] with a fixed pointer at the top.
 * Each slice's size is its real chance. When [winner] is set, the other slices dim.
 *
 * [rotationDegrees] is read only while drawing, and the labels are laid out once per size and set
 * of slices: a frame of a spin just draws them again, turned.
 */
@Composable
internal fun WheelCanvas(
    segments: List<Segment>,
    colorOf: (String) -> Color,
    rotationDegrees: () -> Float,
    winner: String?,
    modifier: Modifier = Modifier
) {
    val measurer = rememberTextMeasurer()
    val colors = segments.map { colorOf(it.option) }
    Spacer(
        modifier.drawWithCache {
            val rim = 10.dp.toPx()
            val radius = size.minDimension / 2f - 6.dp.toPx() - rim
            val center = Offset(size.width / 2f, size.height / 2f + 6.dp.toPx())
            val arcTopLeft = Offset(center.x - radius, center.y - radius)
            val arcSize = Size(radius * 2, radius * 2)

            // Each label runs along the radius, sized to fit its slice's width at its middle; null when none fits.
            val labels = segments.mapIndexed { i, segment ->
                val sweep = (segment.sweepFraction * 360).toFloat()
                val chord = 2 * radius * 0.6f * sin(min(sweep, 170f) / 2f * PI.toFloat() / 180f)
                if (chord < 11.sp.toPx()) return@mapIndexed null
                val dimmed = winner != null && segment.option != winner
                measurer.measure(
                    text = segment.option,
                    style = TextStyle(
                        color = WheelColors.onSegment(colors[i]).copy(alpha = if (dimmed) 0.45f else 1f),
                        fontSize = (chord / 2.6f).coerceIn(9.sp.toPx(), 18.sp.toPx()).toSp(),
                        fontWeight = FontWeight.Bold
                    ),
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    constraints = Constraints(maxWidth = (radius * 0.68f).toInt())
                )
            }

            onDrawBehind {
                // A soft shadow under the wheel, then the golden rim with its bulbs, like a game-show wheel.
                drawCircle(Color.Black.copy(alpha = 0.22f), radius + rim, center + Offset(0f, 5.dp.toPx()))
                drawCircle(
                    Brush.linearGradient(
                        listOf(WheelColors.RimLight, WheelColors.Rim, WheelColors.RimDeep),
                        start = center - Offset(radius, radius),
                        end = center + Offset(radius, radius)
                    ),
                    radius + rim,
                    center
                )
                drawCircle(WheelColors.RimDeep, radius + 1.5f.dp.toPx(), center)
                repeat(BULBS) { i ->
                    val angle = 2 * PI * i / BULBS
                    val bulb = center + Offset(cos(angle).toFloat(), sin(angle).toFloat()) * (radius + rim / 2f)
                    drawCircle(WheelColors.Bulb.copy(alpha = 0.35f), 4.dp.toPx(), bulb)
                    drawCircle(WheelColors.Bulb, 2.2f.dp.toPx(), bulb)
                }

                rotate(rotationDegrees(), pivot = center) {
                    segments.forEachIndexed { i, segment ->
                        val start = -90f + (segment.startFraction * 360).toFloat()
                        val sweep = (segment.sweepFraction * 360).toFloat()
                        val dimmed = winner != null && segment.option != winner
                        val color = colors[i].copy(alpha = if (dimmed) 0.28f else 1f)
                        drawArc(color, start, sweep, useCenter = true, topLeft = arcTopLeft, size = arcSize)
                        if (segments.size > 1) {
                            drawArc(
                                WheelColors.Ink,
                                start,
                                sweep,
                                useCenter = true,
                                topLeft = arcTopLeft,
                                size = arcSize,
                                style = Stroke(width = 3.dp.toPx())
                            )
                        }

                        labels[i]?.let { layout ->
                            rotate(start + sweep / 2f, pivot = center) {
                                drawText(
                                    layout,
                                    topLeft = Offset(
                                        center.x + radius * 0.92f - layout.size.width,
                                        center.y - layout.size.height / 2f
                                    )
                                )
                            }
                        }
                    }
                }

                // Gloss: light from the top left, a little shade at the bottom edge.
                drawCircle(
                    Brush.radialGradient(
                        listOf(Color.White.copy(alpha = 0.30f), Color.White.copy(alpha = 0f)),
                        center = center - Offset(radius * 0.35f, radius * 0.45f),
                        radius = radius * 0.85f
                    ),
                    radius,
                    center
                )
                drawCircle(
                    Brush.radialGradient(
                        0.7f to Color.Transparent,
                        1f to Color.Black.copy(alpha = 0.16f),
                        center = center,
                        radius = radius
                    ),
                    radius,
                    center
                )

                // Hub: an ink ring round a shiny golden cap.
                drawCircle(WheelColors.Ink, 30.dp.toPx(), center)
                drawCircle(
                    Brush.radialGradient(
                        listOf(WheelColors.Bulb, WheelColors.RimLight, WheelColors.Rim),
                        center = center - Offset(6.dp.toPx(), 7.dp.toPx()),
                        radius = 26.dp.toPx()
                    ),
                    22.dp.toPx(),
                    center
                )
                drawCircle(Color.White.copy(alpha = 0.7f), 5.dp.toPx(), center - Offset(8.dp.toPx(), 8.dp.toPx()))

                // Pointer at the top, outside the rotation.
                val tip = Offset(center.x, center.y - radius + 14.dp.toPx())
                val pointer = Path().apply {
                    moveTo(tip.x, tip.y)
                    lineTo(center.x - 16.dp.toPx(), center.y - radius - 18.dp.toPx())
                    lineTo(center.x + 16.dp.toPx(), center.y - radius - 18.dp.toPx())
                    close()
                }
                drawPath(
                    pointer,
                    Brush.verticalGradient(
                        listOf(WheelColors.Bulb, WheelColors.RimLight, WheelColors.Rim),
                        startY = center.y - radius - 18.dp.toPx(),
                        endY = tip.y
                    )
                )
                drawPath(pointer, WheelColors.Ink, style = Stroke(width = 3.dp.toPx()))
            }
        }
    )
}

/** Light bulbs round the rim. */
private const val BULBS = 18

/**
 * Colour of each option by its position in the wheel's full list, so a slice keeps its colour
 * (and matches its chip) when other options are vetoed or shrink.
 */
fun segmentColors(count: Int): List<Color> =
    DecisionEngine.colorSlots(count, WheelColors.Segments.size).map { WheelColors.Segments[it] }
