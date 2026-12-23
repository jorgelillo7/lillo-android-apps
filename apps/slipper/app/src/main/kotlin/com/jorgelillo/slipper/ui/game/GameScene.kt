package com.jorgelillo.slipper.ui.game

import androidx.compose.foundation.Canvas
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.graphics.drawscope.translate
import androidx.compose.ui.text.TextMeasurer
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.drawText
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.unit.dp
import com.jorgelillo.core.designsystem.animationsEnabled
import com.jorgelillo.slipper.domain.Chunk
import com.jorgelillo.slipper.domain.Engine
import com.jorgelillo.slipper.domain.EventKind
import com.jorgelillo.slipper.domain.FurnitureKind
import com.jorgelillo.slipper.domain.GameConfig as C
import com.jorgelillo.slipper.domain.GameEvent
import com.jorgelillo.slipper.domain.KidSkin
import com.jorgelillo.slipper.domain.PowerKind
import com.jorgelillo.slipper.domain.Room
import com.jorgelillo.slipper.domain.SlipperKind
import com.jorgelillo.slipper.domain.SlipperSkin
import com.jorgelillo.slipper.domain.World
import com.jorgelillo.slipper.ui.theme.Kitchen
import com.jorgelillo.slipper.ui.theme.KitchenLook
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.floor
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin

/** Where the floor is, as a share of the canvas height (upright, wide); the room above it. */
private const val FLOOR_AT = 0.84f
private const val FLOOR_AT_WIDE = 0.88f
private const val ROOM_H = 56.0

/** The band that has to fit: the highest jump and the high slippers. */
private const val ACTION_H = 34.0

/**
 * At least this many world units across (portrait), at most this many (landscape). Upright, the
 * width is what limits the zoom: fewer units make the kid and grandma bigger but shorten what can
 * be seen coming (58 × 0.64 ≈ 37 units, 0.7 s at full speed).
 */
private const val VIEW_W = 58.0
private const val MAX_VIEW_W = 110.0

/** The kid's place on screen, as a share of the width: the rest is what's coming. */
private const val KID_AT = 0.36

private const val GRANDMA_H = 17.0

/** The slipper's drawn height over its hit box's. */
private const val SLIPPER_LOOK = 1.4

/** The golden croqueta's drawn size over its hit box's. */
private const val GOLDEN_LOOK = 1.3f
private const val TILE = 5.0
private const val TILE_BAND = 30.0

/** How long the screen shakes after a hit, and how far (world units). */
private const val SHAKE_TIME = 0.25
private const val SHAKE = 1.2

/** The words that pop up over the action; null on the home screen's still. */
internal class SceneLabels(
    val nearMiss: String,
    val ouch: String,
    val blocked: String,
    val sandwich: String,
    val skates: String,
    val tupper: String,
    val remote: String,
    val crash: String,
    /** The first run's lesson, over its slow slippers: jump the low one, stay down for the high one. */
    val jumpIt: String = "",
    val stayDown: String = ""
) {
    fun power(kind: PowerKind): String = when (kind) {
        PowerKind.SANDWICH -> sandwich
        PowerKind.SKATES -> skates
        PowerKind.TUPPER -> tupper
        PowerKind.REMOTE -> remote
    }
}

/** The camera: world units → canvas pixels. */
private class Camera(val unit: Float, val left: Double, val floor: Float) {
    fun x(units: Double) = ((units - left) * unit).toFloat()

    fun y(units: Double) = (floor - units * unit).toFloat()
}

/**
 * The house at one moment of a run, all pixel art: a pure drawing of [world] (shake, pop-ups,
 * crumbs and warnings come from its events and times), so screenshot tests and the home screen can
 * show any moment without playing. The camera follows the kid; the grandma runs in from the left
 * edge as she closes in, and a warning at that edge shows what she is about to throw.
 */
@Composable
internal fun GameScene(
    world: World,
    sprites: GameSprites,
    modifier: Modifier = Modifier,
    skin: SlipperSkin = SlipperSkin.CLASSIC,
    labels: SceneLabels? = null,
    kidSkin: KidSkin = KidSkin.CLASSIC
) = GameScene({ world }, sprites, modifier, skin, labels, kidSkin)

/** The scene of a run being played: [world] is read while drawing, so a new one every frame only redraws. */
@Composable
internal fun GameScene(
    world: () -> World,
    sprites: GameSprites,
    modifier: Modifier = Modifier,
    skin: SlipperSkin = SlipperSkin.CLASSIC,
    labels: SceneLabels? = null,
    kidSkin: KidSkin = KidSkin.CLASSIC
) {
    val text = rememberTextMeasurer()
    val k = Kitchen.look
    // "Remove animations" on: no shake, no blinking kid, a steady warning.
    val flashes = animationsEnabled()
    Canvas(modifier.clipToBounds()) {
        drawScene(world(), sprites, k, text, labels, skin, kidSkin, flashes)
    }
}

/** [GameScene]'s drawing, for anything that paints a moment of a run itself (the shared picture). */
internal fun DrawScope.drawScene(
    world: World,
    sprites: GameSprites,
    k: KitchenLook,
    text: TextMeasurer,
    labels: SceneLabels? = null,
    skin: SlipperSkin = SlipperSkin.CLASSIC,
    kidSkin: KidSkin = KidSkin.CLASSIC,
    flashes: Boolean = true
) {
    val floorPx = size.height * if (size.width > size.height) FLOOR_AT_WIDE else FLOOR_AT
    val unit = max(size.width / MAX_VIEW_W, min(size.width / VIEW_W, floorPx * 0.9 / ACTION_H)).toFloat()
    val view = size.width / unit
    val cam = Camera(unit, world.distance - view * KID_AT, floorPx)

    drawRect(k.background, size = size)
    val (dx, dy) = if (flashes) shake(world) else 0f to 0f
    translate(dx * unit, dy * unit) {
        for (chunk in world.chunks) drawRoom(k, chunk, cam, sprites)
        drawUpstairs(k, cam, sprites)
        drawRect(k.beam, Offset(0f, cam.y(ROOM_H) - unit * 2), Size(size.width, unit * 2))
        drawThings(world, cam, sprites)
        drawGrandma(k, world, cam, sprites)
        drawKid(k, world, cam, sprites, kidSkin, flashes)
        drawSlippers(world, cam, sprites, skin)
        drawEffects(k, world, cam, text, labels, sprites)
    }
    drawWarning(k, world, cam, sprites, skin, flashes)
}

/** A short, fading shake after a hit, a stumble or the catch (world units). */
private fun shake(w: World): Pair<Float, Float> {
    val last =
        w.events.lastOrNull { it.kind == EventKind.HIT || it.kind == EventKind.STUMBLE || it.kind == EventKind.CAUGHT }
            ?: return 0f to 0f
    val age = w.time - last.at
    if (age > SHAKE_TIME) return 0f to 0f
    val strength = SHAKE * (1 - age / SHAKE_TIME) * if (last.kind == EventKind.CAUGHT) 2 else 1
    return (strength * sin(age * 90)).toFloat() to (strength * cos(age * 70) * 0.6).toFloat()
}

/** Sprite names are read on every frame: made once per kind. */
private val FurnitureSprites = FurnitureKind.entries.map { it.name.lowercase() }
private val PowerSprites = PowerKind.entries.map { it.name.lowercase() }
private val KidRunFrames = List(4) { "kid_run_${it + 1}" }

private val FurnitureKind.sprite: String get() = FurnitureSprites[ordinal]

private val PowerKind.sprite: String get() = PowerSprites[ordinal]

/** Furniture (knocked over on skates), toys, croquetas and power-ups bobbing, the cat. */
private fun DrawScope.drawThings(w: World, cam: Camera, sprites: GameSprites) {
    val unit = cam.unit
    for (f in w.furniture) {
        val s = sprites[f.kind.sprite]
        val pixel = (f.kind.w * unit / s.width).toFloat()
        val pixelY = (f.kind.h * unit / s.height).toFloat()
        val left = cam.x(f.x)
        if (left > size.width || left + s.width * pixel < 0) continue
        drawShadow(left + s.width * pixel / 2, cam.y(0.0), s.width * pixel * 0.55f, unit)
        val crashed =
            w.events.any { it.kind == EventKind.CRASH && abs(it.x - f.x) < 0.01 } || (f.bumped && w.skates > 0)
        if (crashed) {
            // Knocked over by the skates: tipped forward.
            rotate(35f, Offset(left + s.width * pixel, cam.y(0.0))) { s.draw(this, left, cam.y(0.0), pixel, pixelY) }
        } else {
            s.draw(this, left, cam.y(0.0), pixel, pixelY)
        }
    }
    for (c in w.croquetas) {
        val croqueta = sprites[if (c.golden) "croqueta_gold" else "croqueta"]
        val bob = sin((w.time * 4 + c.x * 0.3)).toFloat() * 0.4f
        // A golden one is drawn bigger than its hit box, centred on it.
        val grow = if (c.golden) GOLDEN_LOOK else 1f
        val pixel = (C.CROQUETA_W * grow * unit / croqueta.width).toFloat()
        val left = cam.x(c.x) - (grow - 1f) * C.CROQUETA_W.toFloat() * unit / 2
        val bottom = cam.y(c.y + bob) + (grow - 1f) * C.CROQUETA_H.toFloat() * unit / 2
        croqueta.draw(this, left, bottom, pixel)
        val glint = ((w.time * (if (c.golden) 1.6 else 0.8) + c.x * 0.37) % 1.0).toFloat()
        val glintLength = if (c.golden) 0.4f else 0.18f
        if (glint < glintLength) {
            val top = bottom - croqueta.height * pixel
            drawStar(
                Offset(left + croqueta.width * pixel * 0.75f, top + pixel * 3),
                unit * (if (c.golden) 1.6f else 1.1f),
                Color.White,
                1 - glint / glintLength
            )
        }
    }
    for (p in w.powerUps) {
        val s = sprites[p.kind.sprite]
        val bob = sin(w.time * 5 + p.x).toFloat() * 0.6f
        val centre = Offset(cam.x(p.x + C.POWER_W / 2), cam.y(p.y + C.POWER_H / 2 + bob))
        // A soft glow: something worth jumping for.
        drawCircle(Color.White.copy(alpha = 0.55f), radius = unit * 3.4f, center = centre)
        drawCircle(
            Kitchen.Slipper.copy(alpha = 0.25f),
            radius = unit * 3.4f,
            center = centre,
            style = Stroke(unit * 0.4f)
        )
        val pixel = (C.POWER_W * unit / s.width).toFloat()
        s.draw(this, centre.x - s.width * pixel / 2, centre.y + s.height * pixel / 2, pixel)
    }
    for (cat in w.cats) {
        val s = sprites[if ((w.time * 8).toInt() % 2 == 0) "cat_walk_1" else "cat_walk_2"]
        val pixel = (C.CAT_W * unit / s.width).toFloat()
        val left = cam.x(cat.x)
        drawShadow(left + s.width * pixel / 2, cam.y(0.0), s.width * pixel * 0.5f, unit)
        if (cat.fled) {
            // Running off the other way, mirrored.
            scaleX(-1f, left + s.width * pixel / 2) { s.draw(this, left, cam.y(0.0), pixel) }
        } else {
            s.draw(this, left, cam.y(0.0), pixel)
        }
    }
}

private inline fun DrawScope.scaleX(scale: Float, pivotX: Float, block: DrawScope.() -> Unit) =
    drawContext.transform.let { t ->
        t.scale(scale, 1f, Offset(pivotX, 0f))
        block()
        t.scale(1 / scale, 1f, Offset(pivotX, 0f))
    }

private fun DrawScope.drawShadow(centreX: Float, floor: Float, halfWidth: Float, unit: Float) {
    drawOval(
        Color.Black.copy(alpha = 0.16f),
        Offset(centreX - halfWidth, floor - unit * 0.5f),
        Size(halfWidth * 2, unit * 1.0f)
    )
}

/** The grandma: running, or winding up with the slipper raised (and a "!" over her head). */
private fun DrawScope.drawGrandma(k: KitchenLook, w: World, cam: Camera, sprites: GameSprites) {
    val stride = (w.distance / 7).toInt() % 2
    val throwing = !w.caught && (w.windingUp || w.slippers.any { it.x < w.grandmaX + 10 })
    val grandma = sprites[
        when {
            w.caught -> "grandma_catch"
            throwing -> "grandma_throw"
            stride == 0 -> "grandma_run_1"
            else -> "grandma_run_2"
        }
    ]
    val pixel = (GRANDMA_H * cam.unit / sprites["grandma_run_1"].height).toFloat()
    val right = cam.x(w.grandmaX)
    val left = right - grandma.width * pixel
    if (right < 0) return
    drawShadow(left + grandma.width * pixel / 2, cam.y(0.0), grandma.width * pixel * 0.45f, cam.unit)
    val hop = if (throwing || w.caught) 0f else abs(sin(w.distance * 0.45)).toFloat() * cam.unit * 0.6f
    // The angrier she is, the redder her face and the more steam over her head.
    val flush = (w.anger / ANGER_FULL).coerceIn(0.0, 1.0).toFloat()
    grandma.draw(this, left, cam.y(0.0) - hop, pixel, tint = k.shout, tintAmount = flush * 0.45f)
    drawSteam(w, Offset(left + grandma.width * pixel * 0.55f, cam.y(0.0) - hop - grandma.height * pixel), cam.unit)
    val top = cam.y(0.0) - grandma.height * pixel - cam.unit * 2
    if (w.windingUp) {
        drawBubble(k, Offset(left + grandma.width * pixel / 2, top), cam.unit)
    } else if (w.remote > 0) {
        drawTvBubble(k, Offset(left + grandma.width * pixel / 2, top), cam.unit, sprites["tv"])
    }
}

/** Anger at which her face is as red as it gets. */
private const val ANGER_FULL = 0.8

/** Steam puffs rising from [head]: one more for every 0.12 of anger, up to three. */
private fun DrawScope.drawSteam(w: World, head: Offset, unit: Float) {
    val puffs = (w.anger / STEAM_STEP).toInt().coerceAtMost(3)
    for (i in 0 until puffs) {
        val phase = ((w.time * 0.9 + i / 3.0) % 1.0).toFloat()
        val centre = Offset(
            head.x + (i - 1) * unit * 1.6f + sin(w.time * 3 + i).toFloat() * unit * 0.4f,
            head.y - phase * unit * 5
        )
        val radius = unit * (0.9f + phase * 1.1f)
        drawCircle(Color.White.copy(alpha = 0.9f * (1 - phase)), radius, centre)
        drawCircle(Color.Gray.copy(alpha = 0.6f * (1 - phase)), radius, centre, style = Stroke(unit * 0.3f))
    }
}

private const val STEAM_STEP = 0.12

/** A speech bubble with a TV in it: she is watching her soap opera. */
private fun DrawScope.drawTvBubble(k: KitchenLook, centre: Offset, unit: Float, tv: PixelSprite) {
    val half = Size(unit * 3.4f, unit * 2.8f)
    val topLeft = Offset(centre.x - half.width, centre.y - half.height)
    val box = Size(half.width * 2, half.height * 2)
    drawRoundRect(Color.White, topLeft, box, CornerRadius(unit * 1.2f))
    drawRoundRect(k.shout, topLeft, box, CornerRadius(unit * 1.2f), style = Stroke(unit * 0.4f))
    val pixel = unit * 4.4f / tv.width
    tv.draw(this, centre.x - tv.width * pixel / 2, centre.y + tv.height * pixel / 2, pixel)
}

/** A red "!" in a white bubble. */
private fun DrawScope.drawBubble(k: KitchenLook, centre: Offset, unit: Float) {
    drawCircle(Color.White, radius = unit * 2.2f, center = centre)
    drawCircle(
        k.shout,
        radius = unit * 2.2f,
        center = centre,
        style = Stroke(unit * 0.4f)
    )
    drawRect(k.shout, Offset(centre.x - unit * 0.35f, centre.y - unit * 1.3f), Size(unit * 0.7f, unit * 1.6f))
    drawRect(k.shout, Offset(centre.x - unit * 0.35f, centre.y + unit * 0.6f), Size(unit * 0.7f, unit * 0.7f))
}

/** The kid's frame: caught, stumbling, rising, falling, just landed, or one of four run steps. */
private fun kidFrame(w: World): String = when {
    w.caught -> "kid_caught"
    w.kid.stumble > 0 -> "kid_stumble"
    !w.kid.standing -> if (w.kid.vy > 0) "kid_jump" else "kid_fall"
    w.time - w.kid.landedAt < LAND_TIME -> "kid_land"
    else -> KidRunFrames[(w.distance / RUN_STEP).toInt() % KidRunFrames.size]
}

/** How long the landing crouch shows (s), and the distance one run frame covers (world units). */
private const val LAND_TIME = 0.12
private const val RUN_STEP = 3.5

/** The kid: running, jumping, squashed for a moment on landing, blinking while he stumbles. */
private fun DrawScope.drawKid(
    k: KitchenLook,
    w: World,
    cam: Camera,
    sprites: GameSprites,
    kidSkin: KidSkin,
    flashes: Boolean
) {
    val kid = sprites.kid(kidFrame(w), kidSkin)
    // One pixel size for every frame (set by the first run frame), so a pose never rescales him.
    val pixel = (C.KID_H * cam.unit / sprites["kid_run_1"].height).toFloat()
    val centreX = cam.x(w.distance + C.KID_W / 2)
    val ground = Engine.groundUnder(w.furniture, w.distance, w.kid.y)
    // His shadow on whatever is under him, smaller the higher he is.
    val lift = ((w.kid.y - ground) / 25).coerceIn(0.0, 0.7).toFloat()
    drawShadow(centreX, cam.y(ground), kid.width * pixel * 0.45f * (1 - lift), cam.unit)

    // Dust behind his feet while he runs on the floor.
    if (w.kid.standing) {
        for (i in 0..2) {
            val phase = ((w.distance * 0.6 + i / 3.0) % 1.0).toFloat()
            drawCircle(
                k.grout.copy(alpha = 0.7f * (1 - phase)),
                radius = cam.unit * (0.5f + phase),
                center = Offset(centreX - cam.unit * (3 + phase * 6), cam.y(ground + 0.6 + phase))
            )
        }
    }
    // Skates: speed lines, the skates under his feet.
    if (w.skates > 0) {
        for (i in 0..3) {
            val y = cam.y(w.kid.y + 2.0 + i * 2.5)
            drawRect(
                Color.White.copy(alpha = 0.8f),
                Offset(centreX - cam.unit * (9 + i * 2), y),
                Size(
                    cam.unit * 5,
                    cam.unit * 0.4f
                )
            )
        }
    }
    val squash = if (w.time - w.kid.landedAt < 0.1) 0.82f else 1f
    val pixelX = pixel * (2 - squash)
    val pixelY = pixel * squash
    // Stumbling: blinking, or with animations off a steady half-fade.
    val faded = w.kid.stumble > 0 && (!flashes || (w.time * 14).toInt() % 2 == 1)
    kid.draw(
        this,
        centreX - kid.width * pixelX / 2,
        cam.y(w.kid.y),
        pixelX,
        pixelY,
        alpha = if (!faded) {
            1f
        } else if (flashes) {
            0.35f
        } else {
            0.6f
        }
    )
    if (w.skates > 0) {
        val s = sprites["skates"]
        val sp = (C.KID_W * 0.8 * cam.unit / s.width).toFloat()
        s.draw(this, centreX - s.width * sp / 2, cam.y(w.kid.y) + sp * 2, sp)
    }
    if (w.tupper > 0) {
        val s = sprites["tupper"]
        val sp = (3.4 * cam.unit / s.width).toFloat()
        val bob = sin(w.time * 6).toFloat() * cam.unit * 0.3f
        val lift = if (w.shield) 4.0 else 1.0
        s.draw(this, centreX - s.width * sp / 2 - cam.unit * 2f, cam.y(w.kid.y + C.KID_H + lift) + bob, sp)
    }
    if (w.shield) {
        // The sandwich in hand, floating over his head.
        val s = sprites["sandwich"]
        val sp = (3.0 * cam.unit / s.width).toFloat()
        val bob = sin(w.time * 6).toFloat() * cam.unit * 0.3f
        s.draw(this, centreX - s.width * sp / 2, cam.y(w.kid.y + C.KID_H + 1.0) + bob, sp)
    }
}

private fun DrawScope.drawSlippers(w: World, cam: Camera, sprites: GameSprites, skin: SlipperSkin) {
    val slipper = sprites.slipper(skin)
    // Drawn by height: a little taller than its hit box, as it reads at a glance.
    val pixel = (C.SLIPPER_H * SLIPPER_LOOK * cam.unit / slipper.height).toFloat()
    for (s in w.slippers) {
        val left = cam.x(s.x)
        val bottom = cam.y(s.y)
        val centre = Offset(left + slipper.width * pixel / 2, bottom - slipper.height * pixel / 2)
        // A trail of fading copies, then the spinning slipper.
        val angle = (s.spin * 720).toFloat() % 360f
        for (i in 3 downTo 1) {
            val back = cam.unit * 2.2f * i
            rotate(angle - 25f * i, centre.copy(x = centre.x - back)) {
                slipper.draw(this, left - back, bottom, pixel, alpha = 0.32f / i)
            }
        }
        rotate(angle, centre) { slipper.draw(this, left, bottom, pixel) }
    }
}

/** Crumbs, stars and the words that pop up where something happened. */
private fun DrawScope.drawEffects(
    k: KitchenLook,
    w: World,
    cam: Camera,
    text: TextMeasurer,
    labels: SceneLabels?,
    sprites: GameSprites
) {
    // Words that pop up close together stack instead of overlapping.
    var stacked = 0
    for (e in w.events) {
        val age = (w.time - e.at).toFloat()
        val fade = (1 - age / C.EVENT_LIFE.toFloat()).coerceIn(0f, 1f)
        val worded = e.kind != EventKind.JUMP && e.kind != EventKind.STUMBLE && e.kind != EventKind.CAUGHT
        val at = Offset(cam.x(e.x + 2), cam.y(e.y + 2 + if (worded) 4.5 * stacked++ else 0.0))
        when (e.kind) {
            EventKind.CROQUETA -> {
                if (e.far) flyToKid(w, e, age, cam, sprites)
                burst(at, age, cam.unit, Kitchen.Croqueta, count = 6, fade = fade)
                pop(k, text, "+${e.value}", at, age, cam.unit, k.greenText, fade, big = e.value >= 30)
            }

            EventKind.GOLDEN -> {
                if (e.far) flyToKid(w, e, age, cam, sprites)
                burst(at, age, cam.unit, Color(0xFFFFD54A), count = 10, fade = fade)
                pop(k, text, "+${e.value}", at, age, cam.unit, k.shout, fade, big = true)
            }

            EventKind.NEAR_MISS -> labels?.let {
                pop(k, text, "${it.nearMiss} +${e.value}", at, age, cam.unit, k.shout, fade)
            }

            EventKind.HIT, EventKind.STUMBLE -> {
                burst(at, age, cam.unit, Color(0xFFFFD54A), count = 5, fade = fade)
                if (e.kind == EventKind.HIT) labels?.let { pop(k, text, it.ouch, at, age, cam.unit, k.shout, fade) }
            }

            EventKind.BLOCKED -> labels?.let { pop(k, text, it.blocked, at, age, cam.unit, k.greenText, fade) }

            EventKind.POWER -> {
                burst(at, age, cam.unit, Color.White, count = 8, fade = fade)
                labels?.let {
                    pop(k, text, it.power(PowerKind.entries[e.value]), at, age, cam.unit, k.greenText, fade, big = true)
                }
            }

            EventKind.CRASH -> {
                burst(at, age, cam.unit, k.beam, count = 6, fade = fade)
                labels?.let { pop(k, text, it.crash, at, age, cam.unit, k.shout, fade) }
            }

            else -> Unit
        }
    }
    if (labels != null) drawLesson(k, w, cam, text, labels)
}

/**
 * The first run's lesson: what to do, over each slow slipper in flight and, while she winds up for
 * one, at the screen's left edge at the height it will fly.
 */
private fun DrawScope.drawLesson(k: KitchenLook, w: World, cam: Camera, text: TextMeasurer, labels: SceneLabels) {
    fun say(kind: SlipperKind, x: Double) {
        val word = if (kind == SlipperKind.LOW) labels.jumpIt else labels.stayDown
        val y = (if (kind == SlipperKind.LOW) C.LOW_Y else C.HIGH_Y) + C.SLIPPER_H + 2
        pop(k, text, word, Offset(cam.x(x), cam.y(y)), 0f, cam.unit, k.shout, 1f, big = true)
    }
    for (s in w.slippers) if (s.lesson && !s.passed) say(s.kind, s.x + C.SLIPPER_W / 2)
    if (w.lessonThrowNext && w.windingUp) say(w.nextKind, cam.left + 12)
}

/** A croqueta the tupper pulled in: it travels from where it was to the kid over [FLY_TIME]. */
private fun DrawScope.flyToKid(w: World, e: GameEvent, age: Float, cam: Camera, sprites: GameSprites) {
    val t = (age / FLY_TIME).coerceIn(0f, 1f)
    if (t >= 1f) return
    val s = sprites[if (e.kind == EventKind.GOLDEN) "croqueta_gold" else "croqueta"]
    val pixel = (C.CROQUETA_W * cam.unit / s.width).toFloat()
    val fromX = cam.x(e.x)
    val toX = cam.x(w.distance + C.KID_W / 2)
    val fromY = cam.y(e.y)
    val toY = cam.y(w.kid.y + C.KID_H / 2)
    s.draw(this, fromX + (toX - fromX) * t, fromY + (toY - fromY) * t, pixel, alpha = 1f - t * 0.5f)
}

private const val FLY_TIME = 0.2f

/** A four-point pixel star of radius [r] at [c]. */
private fun DrawScope.drawStar(c: Offset, r: Float, color: Color, alpha: Float) {
    val t = r * 0.32f
    drawRect(color, Offset(c.x - r, c.y - t / 2), Size(r * 2, t), alpha = alpha)
    drawRect(color, Offset(c.x - t / 2, c.y - r), Size(t, r * 2), alpha = alpha)
    drawRect(color, Offset(c.x - t * 1.2f, c.y - t * 1.2f), Size(t * 2.4f, t * 2.4f), alpha = alpha)
}

/** Little stars flying out of [at], shrinking as they go. */
private fun DrawScope.burst(at: Offset, age: Float, unit: Float, color: Color, count: Int, fade: Float) {
    for (i in 0 until count) {
        val angle = 2 * PI * i / count + 0.4
        val r = unit * (1 + age * 18)
        val p = Offset(at.x + (cos(angle) * r).toFloat(), at.y + (sin(angle) * r).toFloat() + age * age * unit * 30)
        drawStar(p, unit * (1.3f - age * 1.5f).coerceAtLeast(0.4f), color, fade)
    }
}

/**
 * How far the phone's font size enlarges the words over the action: they share the play field with
 * the slippers, and at the largest sizes one word would hide what is coming.
 */
private const val MAX_WORD_SCALE = 1.3f

/** A word that rises and fades. */
private fun DrawScope.pop(
    k: KitchenLook,
    text: TextMeasurer,
    word: String,
    at: Offset,
    age: Float,
    unit: Float,
    color: Color,
    fade: Float,
    big: Boolean = false
) {
    val style = TextStyle(
        color = color.copy(alpha = fade),
        fontSize = ((if (big) 22 else 17) * min(fontScale, MAX_WORD_SCALE)).dp.toSp(),
        fontWeight = FontWeight.Black
    )
    val layout = text.measure(word, style)
    val topLeft = Offset(at.x - layout.size.width / 2, at.y - layout.size.height - age * unit * 8)
    drawRoundRect(
        k.popBubble.copy(alpha = 0.85f * fade),
        topLeft - Offset(unit * 0.6f, unit * 0.2f),
        Size(layout.size.width + unit * 1.2f, layout.size.height + unit * 0.4f),
        CornerRadius(unit)
    )
    drawText(layout, topLeft = topLeft)
}

/**
 * She is off screen and about to throw: a warning at the left edge, blinking unless animations are
 * off, at the height the slipper will fly, with an arrow that says the same without colour or
 * position: up for a low one (jump it), down for a high one (stay down).
 */
private fun DrawScope.drawWarning(
    k: KitchenLook,
    w: World,
    cam: Camera,
    sprites: GameSprites,
    skin: SlipperSkin,
    flashes: Boolean
) {
    if (!w.windingUp || cam.x(w.grandmaX) > 0) return
    if (flashes && (w.time * 10).toInt() % 2 == 1) return
    val y = cam.y(if (w.nextKind == SlipperKind.LOW) C.LOW_Y + 1.5 else C.HIGH_Y + 1.5)
    val u = cam.unit
    val path = Path().apply {
        moveTo(u * 0.5f, y)
        lineTo(u * 3.5f, y - u * 2.5f)
        lineTo(u * 3.5f, y + u * 2.5f)
        close()
    }
    drawPath(path, k.shout)
    val slipper = sprites.slipper(skin)
    val pixel = (4.5 * u / slipper.width).toFloat()
    drawRoundRect(Color.White, Offset(u * 4f, y - u * 2.2f), Size(u * 5.5f, u * 4.4f), CornerRadius(u))
    slipper.draw(this, u * 4.5f, y + slipper.height * pixel / 2, pixel)
    // Her furious face beside it: she is about to throw.
    val face = sprites["grandma_face"]
    val facePixel = 5 * u / face.height
    face.draw(this, u * 10.5f, y + face.height * facePixel / 2, facePixel)
    // Above the slipper for a low one, below it for a high one: clear of the kid either way.
    val low = w.nextKind == SlipperKind.LOW
    drawWarningArrow(k, Offset(u * 6.75f, y + if (low) -u * 5.2f else u * 5.2f), u, up = low)
}

/** A white disc with an arrow in it, pointing [up] (jump) or down (stay down). */
private fun DrawScope.drawWarningArrow(k: KitchenLook, centre: Offset, u: Float, up: Boolean) {
    drawCircle(Color.White, radius = u * 2.4f, center = centre)
    drawCircle(k.shout, radius = u * 2.4f, center = centre, style = Stroke(u * 0.4f))
    val dir = if (up) -1f else 1f
    val head = Path().apply {
        moveTo(centre.x, centre.y + dir * u * 1.7f)
        lineTo(centre.x - u * 1.4f, centre.y + dir * u * 0.1f)
        lineTo(centre.x + u * 1.4f, centre.y + dir * u * 0.1f)
        close()
    }
    drawPath(head, k.shout)
    drawRect(
        k.shout,
        Offset(centre.x - u * 0.45f, if (up) centre.y else centre.y - u * 1.5f),
        Size(u * 0.9f, u * 1.5f)
    )
}

/**
 * The band above the ceiling (upright screens show it under the score): striped wallpaper, a
 * picture rail with pictures, windows, clocks and plants moving at half the speed of the house, and
 * on tall screens a second, farther row (smaller, dimmer, slower) so the wall is never bare.
 */
private fun DrawScope.drawUpstairs(k: KitchenLook, cam: Camera, sprites: GameSprites) {
    val rail = cam.y(ROOM_H) - cam.unit * 3
    if (rail < cam.unit * 4) return
    val back = cam.left * UPSTAIRS_SPEED
    var x = floor(back / STRIPE) * STRIPE
    while ((x - back) * cam.unit < size.width) {
        drawRect(
            k.upstairsLine.copy(alpha = 0.22f),
            Offset(((x - back) * cam.unit).toFloat(), 0f),
            Size(cam.unit * 1.6f, rail)
        )
        x += STRIPE
    }
    drawRect(k.beam.copy(alpha = 0.5f), Offset(0f, rail - cam.unit * 13), Size(size.width, cam.unit * 0.6f))
    if (rail < cam.unit * 14) return
    drawDecorRow(k, cam, sprites, back, UPSTAIRS_GAP, NEAR_ROW, rail - cam.unit * 1.5f, scale = 1.0, alpha = 1f)
    val farRail = rail - cam.unit * FAR_ROW_ABOVE
    if (farRail < cam.unit * 12) return
    drawRect(k.beam.copy(alpha = 0.35f), Offset(0f, farRail), Size(size.width, cam.unit * 0.6f))
    val farBack = cam.left * FAR_SPEED
    drawDecorRow(k, cam, sprites, farBack, FAR_GAP, FAR_ROW, farRail - cam.unit, scale = 0.8, alpha = 0.7f)
}

/** One row of wall decoration repeating every [gap] world units from [back], bottoms on [bottom]. */
private fun DrawScope.drawDecorRow(
    k: KitchenLook,
    cam: Camera,
    sprites: GameSprites,
    back: Double,
    gap: Double,
    names: List<String>,
    bottom: Float,
    scale: Double,
    alpha: Float
) {
    var i = floor(back / gap).toInt() - 1
    while ((i * gap - back) * cam.unit < size.width) {
        val name = names[Math.floorMod(i, names.size)]
        val s = sprites.scenery(name, k)
        val pixel = (DECOR_H.getValue(name) * scale * cam.unit / s.height).toFloat()
        s.draw(this, ((i * gap - back) * cam.unit).toFloat(), bottom, pixel, alpha = alpha)
        i++
    }
}

/** How fast the upstairs layer moves against the house, its stripes and its pictures (world units). */
private const val UPSTAIRS_SPEED = 0.5
private const val STRIPE = 5.0
private const val UPSTAIRS_GAP = 22.0
private val NEAR_ROW = listOf("window", "frame", "plant", "clock", "frame", "shelf")

/** The farther row: how high over the near one, how slow, how spread, and what hangs there. */
private const val FAR_ROW_ABOVE = 16f
private const val FAR_SPEED = 0.3
private const val FAR_GAP = 17.0
private val FAR_ROW = listOf("frame", "clock", "cabinet", "frame", "window", "shelf")

/** Each wall decoration's height in world units, whatever its sprite's size. */
private val DECOR_H = mapOf(
    "window" to 10.8,
    "frame" to 7.2,
    "clock" to 6.0,
    "shelf" to 6.0,
    "plant" to 9.6,
    "cabinet" to 6.6,
    "lamp" to 6.5
)

/** The low decoration of each room, alternating from chunk to chunk. */
private val KITCHEN_LOW = listOf("window", "shelf")
private val HALL_LOW = listOf("frame", "clock")
private val LIVING_ROOM_LOW = listOf("window", "plant")

/** One chunk of a room: wall, its decoration and the floor, across the chunk's width. */
private fun DrawScope.drawRoom(k: KitchenLook, chunk: Chunk, cam: Camera, sprites: GameSprites) {
    val left = cam.x(chunk.start)
    val right = cam.x(chunk.end)
    if (right < 0 || left > size.width) return
    val ceiling = cam.y(ROOM_H)
    // A pixel wider than the chunk: no hairline where two chunks meet.
    val width = right - left + 1f
    val wall = when (chunk.room) {
        Room.KITCHEN -> k.kitchenWall
        Room.HALL -> k.hallPaper
        Room.LIVING_ROOM -> k.livingPaper
    }
    // The wall from the top of the screen: above the ceiling beam is the floor upstairs, darker.
    drawRect(k.upstairs, Offset(left, 0f), Size(width, ceiling))
    drawRect(wall, Offset(left, ceiling), Size(width, cam.floor - ceiling))
    when (chunk.room) {
        Room.KITCHEN -> drawTiles(k, chunk, cam)

        Room.HALL -> {
            var x = floor(chunk.start / 4) * 4
            while (x < chunk.end) {
                drawRect(k.hallStripe, Offset(cam.x(x), ceiling), Size(cam.unit * 1.2f, cam.floor - ceiling))
                x += 4
            }
        }

        Room.LIVING_ROOM -> {
            drawRect(k.wainscot, Offset(left, cam.y(12.0)), Size(width, cam.unit * 12f))
            drawRect(k.wainscotEdge, Offset(left, cam.y(12.0)), Size(width, cam.unit * 1f))
        }
    }
    // Decoration chosen from the chunk's index: always the same house for a seed. One low piece
    // and one high piece per chunk, and a lamp from the ceiling, so the wall is never bare.
    fun pixel(name: String, s: PixelSprite) = (DECOR_H.getValue(name) * cam.unit / s.height).toFloat()
    val (low, high) = when (chunk.room) {
        Room.KITCHEN -> KITCHEN_LOW[chunk.index % 2] to "cabinet"
        Room.HALL -> HALL_LOW[chunk.index % 2] to "frame"
        Room.LIVING_ROOM -> LIVING_ROOM_LOW[chunk.index % 2] to "frame"
    }
    val lowSprite = sprites.scenery(low, k)
    val lowBottom = if (low == "plant") cam.floor else cam.y(if (low == "shelf") 38.0 else 34.0)
    lowSprite.draw(this, left + width * 0.45f, lowBottom, pixel(low, lowSprite))
    val highSprite = sprites.scenery(high, k)
    highSprite.draw(this, left + width * 0.1f, cam.y(47.0), pixel(high, highSprite))
    val lamp = sprites["lamp"]
    val lampLeft = left + width * 0.75f
    val lampPixel = pixel("lamp", lamp)
    val lampBottom = ceiling + lamp.height * lampPixel
    if (k.lampGlow.alpha > 0f) {
        drawCircle(
            k.lampGlow,
            radius = cam.unit * 16f,
            center = Offset(lampLeft + lamp.width * lampPixel * 0.5f, lampBottom)
        )
    }
    lamp.draw(this, lampLeft, lampBottom, lampPixel)
    drawRect(k.upstairsLine, Offset(left, ceiling - cam.unit * 3), Size(width, cam.unit * 0.8f))

    val floorColor = when (chunk.room) {
        Room.KITCHEN -> k.floor
        Room.HALL -> k.hallFloor
        Room.LIVING_ROOM -> k.livingFloor
    }
    drawRect(floorColor, Offset(left, cam.floor), Size(width, size.height - cam.floor))
    drawRect(k.floorEdge, Offset(left, cam.floor), Size(width, cam.unit * 1.2f))
    // Floor tiles in rows, offset like real ones, each with a lit top edge and a shaded bottom
    // one: chunky pixel tiles rather than a slab.
    val rowH = cam.unit * 4
    val edge = cam.unit * 0.5f
    var row = 0
    var top = cam.floor + cam.unit * 1.2f
    while (top < size.height) {
        drawRect(Color.White.copy(alpha = 0.14f), Offset(left, top), Size(width, edge))
        drawRect(Color.Black.copy(alpha = 0.10f), Offset(left, top + rowH - edge * 1.5f), Size(width, edge))
        var x = floor(chunk.start / 12) * 12 + if (row % 2 == 0) 0.0 else 6.0
        while (x < chunk.end) {
            drawRect(k.plank, Offset(cam.x(x), top), Size(edge, rowH))
            drawRect(
                Color.White.copy(alpha = 0.12f),
                Offset(cam.x(x) + edge, top + edge),
                Size(edge, rowH - edge * 2.5f)
            )
            // A glint on each tile's top left corner.
            drawRect(
                Color.White.copy(alpha = 0.22f),
                Offset(cam.x(x) + edge * 2.5f, top + edge * 1.5f),
                Size(edge * 2, edge)
            )
            x += 12
        }
        drawRect(k.plank, Offset(left, top + rowH - cam.unit * 0.25f), Size(width, cam.unit * 0.5f))
        top += rowH
        row++
    }
}

/** Blue and white tiles from the floor up to [TILE_BAND], anchored to the world (they scroll with it). */
private fun DrawScope.drawTiles(k: KitchenLook, chunk: Chunk, cam: Camera) {
    drawRect(
        k.grout,
        Offset(cam.x(chunk.start), cam.y(TILE_BAND)),
        Size(cam.x(chunk.end) - cam.x(chunk.start), cam.unit * TILE_BAND.toFloat())
    )
    val gap = cam.unit * 0.3f
    var col = floor(chunk.start / TILE).toInt()
    while (col * TILE < chunk.end) {
        var row = 0
        while (row * TILE < TILE_BAND) {
            val color: Color = if ((row + col) % 2 == 0) k.tile else k.tileWhite
            // Clipped to the chunk, but the grout only on the tile's own edges: two chunks meeting
            // mid-tile draw one tile, not two halves with a seam.
            val tileLeft = cam.x(col * TILE)
            val tileRight = cam.x((col + 1) * TILE)
            val x0 = max(tileLeft + gap, cam.x(chunk.start))
            val x1 = min(tileRight - gap, cam.x(chunk.end))
            if (x1 > x0) {
                drawRect(
                    color,
                    Offset(x0, cam.y((row + 1) * TILE) + gap),
                    Size(x1 - x0, cam.unit * TILE.toFloat() - 2 * gap)
                )
            }
            row++
        }
        col++
    }
}

/** The newest events since [after] (run time): what the sounds and the vibration react to. */
internal fun World.eventsSince(after: Double): List<GameEvent> = events.filter { it.at > after }
