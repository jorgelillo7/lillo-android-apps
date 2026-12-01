package com.jorgelillo.slipper.ui.home

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.outlined.Info
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.toggleableState
import androidx.compose.ui.state.ToggleableState
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.jorgelillo.core.designsystem.AboutTexts
import com.jorgelillo.core.designsystem.LilloAboutSheet
import com.jorgelillo.core.designsystem.LilloBigButton
import com.jorgelillo.core.designsystem.LilloPage
import com.jorgelillo.core.designsystem.LilloSecondaryButton
import com.jorgelillo.core.designsystem.isShortScreen
import com.jorgelillo.core.designsystem.isWideScreen
import com.jorgelillo.core.platform.LilloLinks
import com.jorgelillo.slipper.BuildConfig
import com.jorgelillo.slipper.R
import com.jorgelillo.slipper.data.Saved
import com.jorgelillo.slipper.domain.Cat
import com.jorgelillo.slipper.domain.Chunk
import com.jorgelillo.slipper.domain.Croqueta
import com.jorgelillo.slipper.domain.Furniture
import com.jorgelillo.slipper.domain.FurnitureKind
import com.jorgelillo.slipper.domain.GameConfig
import com.jorgelillo.slipper.domain.Kid
import com.jorgelillo.slipper.domain.KidSkin
import com.jorgelillo.slipper.domain.PowerKind
import com.jorgelillo.slipper.domain.PowerUp
import com.jorgelillo.slipper.domain.Recipe
import com.jorgelillo.slipper.domain.Room
import com.jorgelillo.slipper.domain.Slipper
import com.jorgelillo.slipper.domain.SlipperKind
import com.jorgelillo.slipper.domain.SlipperSkin
import com.jorgelillo.slipper.domain.World
import com.jorgelillo.slipper.ui.formatScore
import com.jorgelillo.slipper.ui.game.GameScene
import com.jorgelillo.slipper.ui.game.GameSprites
import com.jorgelillo.slipper.ui.game.rememberGameSprites
import com.jorgelillo.slipper.ui.theme.Kitchen
import kotlin.math.min

/** A still of a run for the home screen: the kid leaping onto the table, grandma close behind. */
internal val PosterWorld = World(
    seed = 0,
    time = 9.0,
    distance = 40.0,
    kid = Kid(y = 13.0, vy = 10.0, airTime = 0.2),
    gap = 11.0,
    chunks = listOf(Chunk(0, -100.0, 300.0, Room.KITCHEN)),
    furniture = listOf(Furniture(FurnitureKind.TABLE, 50.0), Furniture(FurnitureKind.CHAIR, 75.0)),
    slippers = listOf(Slipper(33.0, SlipperKind.LOW, GameConfig.SLIPPER_SPEED, spin = 0.0)),
    cats = listOf(Cat(88.0)),
    powerUps = listOf(PowerUp(PowerKind.SANDWICH, 70.0, 18.0)),
    croquetas = listOf(Croqueta(54.0, 10.5), Croqueta(60.0, 10.5), Croqueta(66.0, 10.5), Croqueta(77.0, 14.0))
)

@Composable
internal fun HomeScreen(
    saved: Saved,
    today: Long,
    challenge: Int?,
    onPlay: () -> Unit,
    onDaily: () -> Unit,
    onDismissChallenge: () -> Unit,
    onSkin: (SlipperSkin) -> Unit,
    onToggleSound: () -> Unit,
    onAbout: () -> Unit,
    /** False when the challenge was made with another version of the game: the run won't be identical. */
    challengeSameRun: Boolean = true,
    onKidSkin: (KidSkin) -> Unit = {},
    onRecetario: () -> Unit = {}
) {
    val sprites = rememberGameSprites()
    // Tablets in landscape: the scene on the left, the pickers and the buttons on the right.
    val wide = isWideScreen()
    val actions: @Composable ColumnScope.() -> Unit = {
        LilloBigButton(stringResource(R.string.play), onPlay, modifier = Modifier.testTag("play"))
        DailyButton(saved, today, onDaily)
    }
    LilloPage(
        title = null,
        onBack = null,
        sideActionsWhenShort = true,
        readable = !wide,
        actions = {
            val sound = stringResource(if (saved.muted) R.string.sound_off else R.string.sound_on)
            TextButton(
                onClick = onToggleSound,
                modifier = Modifier.testTag("sound").semantics {
                    contentDescription = sound
                    role = Role.Switch
                    toggleableState = ToggleableState(!saved.muted)
                }
            ) {
                Text(if (saved.muted) "🔇" else "🔊", style = MaterialTheme.typography.titleLarge)
            }
            IconButton(onClick = onAbout, modifier = Modifier.testTag("about")) {
                Icon(Icons.Outlined.Info, contentDescription = stringResource(R.string.about), tint = Kitchen.Ink)
            }
        },
        bottom = { if (!wide) actions() }
    ) {
        val showcase: @Composable ColumnScope.() -> Unit = {
            Showcase(saved, sprites, challenge, challengeSameRun, onDismissChallenge, poster = !wide)
        }
        val choices: @Composable ColumnScope.() -> Unit = {
            SkinPicker(saved, sprites, onSkin)
            OutfitPicker(saved, sprites, onKidSkin)
            TextButton(
                onClick = onRecetario,
                modifier = Modifier.align(Alignment.CenterHorizontally).testTag("recetario")
            ) {
                Text(
                    "📖 " + stringResource(R.string.recetario_open, saved.recipes, Recipe.entries.size),
                    color = Kitchen.GreenText,
                    fontWeight = FontWeight.Bold
                )
            }
        }
        if (wide) {
            Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(32.dp)) {
                Column(
                    Modifier.weight(1.2f).fillMaxHeight().verticalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.Center
                ) {
                    showcase()
                    GameScene(
                        remember { PosterWorld },
                        sprites,
                        Modifier
                            .fillMaxWidth()
                            .aspectRatio(1.6f)
                            .padding(vertical = 8.dp)
                            .clip(RoundedCornerShape(20.dp)),
                        skin = saved.skin,
                        kidSkin = saved.kidSkin
                    )
                }
                Column(
                    Modifier.weight(1f).fillMaxHeight().verticalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.Center
                ) {
                    choices()
                    Spacer(Modifier.height(16.dp))
                    actions()
                }
            }
        } else {
            Column(Modifier.fillMaxWidth().verticalScroll(rememberScrollState())) {
                showcase()
                choices()
                Spacer(Modifier.height(8.dp))
            }
        }
    }
}

/**
 * The title, the tagline, the home's still of a run (unless the layout places it itself: [poster]
 * false), the best score and a friend's challenge.
 */
@Composable
private fun ColumnScope.Showcase(
    saved: Saved,
    sprites: GameSprites,
    challenge: Int?,
    challengeSameRun: Boolean,
    onDismissChallenge: () -> Unit,
    poster: Boolean
) {
    Text(
        stringResource(R.string.app_name),
        style = MaterialTheme.typography.displaySmall,
        fontWeight = FontWeight.Black,
        color = Kitchen.Shout,
        textAlign = TextAlign.Center,
        modifier = Modifier.fillMaxWidth().padding(top = 8.dp)
    )
    Text(
        stringResource(R.string.home_tagline),
        color = Kitchen.Muted,
        textAlign = TextAlign.Center,
        modifier = Modifier.fillMaxWidth().padding(top = 8.dp)
    )
    if (poster) {
        // Short screens (landscape, handhelds): a smaller scene, so the slipper picker shows without scrolling.
        val short = isShortScreen()
        GameScene(
            remember { PosterWorld },
            sprites,
            Modifier
                .align(Alignment.CenterHorizontally)
                .fillMaxWidth(if (short) 0.5f else 1f)
                .aspectRatio(if (short) 2.4f else 1.8f)
                .padding(vertical = 8.dp)
                .clip(RoundedCornerShape(20.dp)),
            skin = saved.skin,
            kidSkin = saved.kidSkin
        )
    }
    if (saved.best > 0) {
        Text(
            stringResource(R.string.best_score, formatScore(saved.best)),
            style = MaterialTheme.typography.titleLarge,
            fontWeight = FontWeight.Bold,
            color = Kitchen.Ink,
            textAlign = TextAlign.Center,
            modifier = Modifier.fillMaxWidth().testTag("best")
        )
    }
    if (challenge != null) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            modifier = Modifier.fillMaxWidth().testTag("challenge_banner")
        ) {
            Text(
                stringResource(R.string.challenge_banner, formatScore(challenge)),
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold,
                color = Kitchen.Shout,
                textAlign = TextAlign.Center,
                modifier = Modifier.weight(1f)
            )
            IconButton(onClick = onDismissChallenge, modifier = Modifier.testTag("dismiss_challenge")) {
                Icon(
                    Icons.Filled.Close,
                    contentDescription = stringResource(R.string.dismiss_challenge),
                    tint = Kitchen.Muted
                )
            }
        }
        if (!challengeSameRun) {
            Text(
                stringResource(R.string.challenge_other_version),
                color = Kitchen.Muted,
                style = MaterialTheme.typography.bodySmall,
                textAlign = TextAlign.Center,
                modifier = Modifier.fillMaxWidth()
            )
        }
    }
}

/**
 * The run of the day, with today's best once played; until then a "not played today" tag on its
 * corner, in words and a shape, not a coloured dot alone.
 */
@Composable
private fun DailyButton(saved: Saved, today: Long, onDaily: () -> Unit) = Box(Modifier.padding(top = 8.dp)) {
    val best = saved.dailyBest(today)
    LilloSecondaryButton(
        "📅 " + stringResource(R.string.daily) +
            if (best > 0) " · " + stringResource(R.string.daily_best, formatScore(best)) else "",
        onDaily,
        Modifier.padding(top = 6.dp).testTag("daily"),
        contentColor = Kitchen.Ink
    )
    if (saved.dailyDay != today) {
        Text(
            stringResource(R.string.daily_not_played),
            style = MaterialTheme.typography.labelMedium,
            fontWeight = FontWeight.Black,
            color = Kitchen.Raised,
            modifier = Modifier
                .align(Alignment.TopEnd)
                .padding(end = 12.dp)
                .background(Kitchen.Shout, RoundedCornerShape(10.dp))
                .padding(horizontal = 8.dp, vertical = 2.dp)
                .testTag("daily_not_played")
        )
    }
}

/** The slipper she throws: unlocked with croquetas eaten over all runs; the locked ones say how many. */
@Composable
private fun SkinPicker(saved: Saved, sprites: GameSprites, onSkin: (SlipperSkin) -> Unit) = Column {
    Text(
        stringResource(R.string.skins_title),
        style = MaterialTheme.typography.titleSmall,
        fontWeight = FontWeight.Bold,
        color = Kitchen.Muted,
        modifier = Modifier.padding(top = 12.dp, bottom = 6.dp)
    )
    Row(Modifier.fillMaxWidth().selectableGroup(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        SlipperSkin.entries.forEach { skin ->
            val unlocked = skin.unlocked(saved.croquetas)
            val selected = saved.skin == skin
            val name = stringResource(skin.label)
            Column(
                Modifier
                    .weight(1f)
                    .clip(RoundedCornerShape(16.dp))
                    .background(if (selected) Kitchen.Raised else Kitchen.Raised.copy(alpha = 0.5f))
                    .border(2.dp, if (selected) Kitchen.Green else Color.Transparent, RoundedCornerShape(16.dp))
                    .selectable(selected, enabled = unlocked, role = Role.RadioButton) { onSkin(skin) }
                    .padding(vertical = 8.dp)
                    .testTag("skin_${skin.name.lowercase()}"),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                val slipper = sprites.slipper(skin)
                Canvas(Modifier.size(44.dp, 22.dp).alpha(if (unlocked) 1f else 0.35f)) {
                    val pixel = min(size.width / slipper.width, size.height / slipper.height)
                    val left = (size.width - slipper.width * pixel) / 2
                    slipper.draw(this, left, size.height / 2 + slipper.height * pixel / 2, pixel)
                }
                Text(
                    if (unlocked) {
                        name
                    } else {
                        "🔒 " +
                            pluralStringResource(R.plurals.skin_locked, skin.unlockAt, skin.unlockAt)
                    },
                    style = MaterialTheme.typography.labelMedium,
                    color = Kitchen.Ink,
                    textAlign = TextAlign.Center,
                    maxLines = 2
                )
            }
        }
    }
}

/** What the kid wears: unlocked with recipes (every few golden croquetas); the locked ones say how many. */
@Composable
private fun OutfitPicker(saved: Saved, sprites: GameSprites, onKidSkin: (KidSkin) -> Unit) = Column {
    Text(
        stringResource(R.string.outfits_title),
        style = MaterialTheme.typography.titleSmall,
        fontWeight = FontWeight.Bold,
        color = Kitchen.Muted,
        modifier = Modifier.padding(top = 12.dp, bottom = 6.dp)
    )
    Row(Modifier.fillMaxWidth().selectableGroup(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        KidSkin.entries.forEach { skin ->
            val unlocked = skin.unlocked(saved.recipes)
            val selected = saved.kidSkin == skin
            Column(
                Modifier
                    .weight(1f)
                    .clip(RoundedCornerShape(16.dp))
                    .background(if (selected) Kitchen.Raised else Kitchen.Raised.copy(alpha = 0.5f))
                    .border(2.dp, if (selected) Kitchen.Green else Color.Transparent, RoundedCornerShape(16.dp))
                    .selectable(selected, enabled = unlocked, role = Role.RadioButton) { onKidSkin(skin) }
                    .padding(vertical = 8.dp)
                    .testTag("outfit_${skin.name.lowercase()}"),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                val kid = sprites.kid("kid_run_1", skin)
                Canvas(Modifier.size(28.dp, 36.dp).alpha(if (unlocked) 1f else 0.35f)) {
                    val pixel = min(size.width / kid.width, size.height / kid.height)
                    val left = (size.width - kid.width * pixel) / 2
                    kid.draw(this, left, size.height, pixel)
                }
                Text(
                    if (unlocked) {
                        stringResource(skin.label)
                    } else {
                        "🔒 " + pluralStringResource(R.plurals.outfit_locked, skin.unlockAt, skin.unlockAt)
                    },
                    style = MaterialTheme.typography.labelMedium,
                    color = Kitchen.Ink,
                    textAlign = TextAlign.Center,
                    maxLines = 2
                )
            }
        }
    }
}

internal val KidSkin.label: Int get() = when (this) {
    KidSkin.CLASSIC -> R.string.outfit_classic
    KidSkin.PAJAMAS -> R.string.outfit_pajamas
    KidSkin.TRACKSUIT -> R.string.outfit_tracksuit
    KidSkin.CARNIVAL -> R.string.outfit_carnival
}

internal val SlipperSkin.label: Int get() = when (this) {
    SlipperSkin.CLASSIC -> R.string.skin_classic
    SlipperSkin.CHECKED -> R.string.skin_checked
    SlipperSkin.FLIP_FLOP -> R.string.skin_flip_flop
    SlipperSkin.BUNNY -> R.string.skin_bunny
}

@Composable
internal fun AboutSheet(onDismiss: () -> Unit) = LilloAboutSheet(
    icon = painterResource(R.drawable.ic_launcher_foreground),
    iconBackground = Kitchen.Day.tile,
    containerColor = Kitchen.Raised,
    texts = AboutTexts(
        title = stringResource(R.string.app_name),
        version = stringResource(R.string.about_version, BuildConfig.VERSION_NAME),
        body = stringResource(R.string.about_body),
        rate = stringResource(R.string.about_rate),
        privacy = stringResource(R.string.about_open_privacy)
    ),
    privacyUrl = LilloLinks.privacyPolicy("slipper"),
    playStoreUrl = LilloLinks.playStore(BuildConfig.APPLICATION_ID),
    onDismiss = onDismiss
)
