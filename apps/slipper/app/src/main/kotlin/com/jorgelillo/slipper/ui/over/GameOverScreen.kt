package com.jorgelillo.slipper.ui.over

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalResources
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.jorgelillo.core.designsystem.LilloBigButton
import com.jorgelillo.core.designsystem.LilloPage
import com.jorgelillo.core.designsystem.LilloSecondaryButton
import com.jorgelillo.core.designsystem.isShortScreen
import com.jorgelillo.slipper.R
import com.jorgelillo.slipper.domain.Chunk
import com.jorgelillo.slipper.domain.Errand
import com.jorgelillo.slipper.domain.Furniture
import com.jorgelillo.slipper.domain.FurnitureKind
import com.jorgelillo.slipper.domain.KidSkin
import com.jorgelillo.slipper.domain.Recipe
import com.jorgelillo.slipper.domain.Room
import com.jorgelillo.slipper.domain.SlipperSkin
import com.jorgelillo.slipper.domain.World
import com.jorgelillo.slipper.ui.book.label as recipeLabel
import com.jorgelillo.slipper.ui.formatScore
import com.jorgelillo.slipper.ui.game.GameScene
import com.jorgelillo.slipper.ui.game.rememberGameSprites
import com.jorgelillo.slipper.ui.home.errandText
import com.jorgelillo.slipper.ui.home.label
import com.jorgelillo.slipper.ui.home.streakLabel
import com.jorgelillo.slipper.ui.theme.Kitchen
import kotlinx.coroutines.launch

/** The end of every run: she has caught him, slipper tucked under her arm. */
private val CaughtWorld = World(
    seed = 0,
    time = 30.0,
    distance = 100.0,
    gap = 3.0,
    chunks = (0 until 5).map { Chunk(it, 40.0 + it * 50, 90.0 + it * 50, Room.KITCHEN) },
    furniture = listOf(Furniture(FurnitureKind.CHAIR, 118.0)),
    nextThrow = 30.1,
    caught = true
)

/** What a finished run brings to the result screen. */
internal data class RunResult(
    val score: Int,
    val previousBest: Int,
    val croquetas: Int,
    val nearMisses: Int,
    val daily: Boolean,
    /** The skin this run unlocked. */
    val unlocked: SlipperSkin?,
    /** Croquetas still needed for the next skin; null when all are unlocked. */
    val croquetasToNext: Int?,
    /** Golden croquetas found in this run. */
    val golden: Int = 0,
    /** The recipes this run added to the book. */
    val newRecipes: List<Recipe> = emptyList(),
    /** The kid's outfit this run unlocked. */
    val outfit: KidSkin? = null,
    /** The day it was played (epoch day), for the run of the day's picture. */
    val day: Long? = null,
    /** The day's errands this run did: a golden croqueta each. */
    val errands: List<Errand> = emptyList(),
    /** Days in a row with the run of the day played, this one included. */
    val streak: Int = 0
) {
    /** A better score than an earlier one (the first run sets none). */
    val record: Boolean get() = previousBest in 1..<score
}

/** The result: the score, a record or the challenge's verdict, what it unlocked, and the next run. */
@Composable
internal fun GameOverScreen(
    result: RunResult,
    skin: SlipperSkin,
    challenge: Int?,
    onRetry: () -> Unit,
    onChallengeFriend: () -> Unit,
    onHome: () -> Unit,
    /** False for the first run's lesson: a friend would replay different slippers. */
    canChallenge: Boolean = true,
    /** Wear the slipper this run unlocked, right away. */
    onWear: (SlipperSkin) -> Unit = {},
    kidSkin: KidSkin = KidSkin.CLASSIC,
    /** Wear the outfit this run unlocked, right away. */
    onWearOutfit: (KidSkin) -> Unit = {},
    /** The text sent with the picture (the score and the link to the same run). */
    pictureMessage: () -> String = { "" }
) {
    val sprites = rememberGameSprites()
    val context = LocalContext.current
    val look = Kitchen.look
    val measurer = rememberTextMeasurer()
    val scope = rememberCoroutineScope()
    var sharing by remember { mutableStateOf(false) }
    // The run of the day and a record travel as a picture; a friend's challenge is answered with a link.
    val pictured = result.daily || (result.record && canChallenge && challenge == null)
    val cardTexts = result.day?.takeIf { pictured }?.let { dailyCardTexts(result, it) }
    LilloPage(
        title = null,
        onBack = null,
        sideActionsWhenShort = true,
        readable = true,
        bottom = {
            LilloBigButton(stringResource(R.string.retry), onRetry, modifier = Modifier.testTag("retry"))
            if (cardTexts != null) {
                // A picture of the result, with the link to the same run.
                LilloSecondaryButton(
                    stringResource(R.string.share_picture),
                    {
                        // One picture at a time: a second tap while it is painted opens no second share sheet.
                        if (!sharing) {
                            sharing = true
                            scope.launch {
                                try {
                                    shareDailyCard(
                                        context,
                                        cardTexts,
                                        look,
                                        sprites,
                                        measurer,
                                        skin,
                                        kidSkin,
                                        pictureMessage()
                                    )
                                } finally {
                                    sharing = false
                                }
                            }
                        }
                    },
                    Modifier.padding(top = 8.dp).testTag("share_daily"),
                    contentColor = Kitchen.Ink
                )
            } else if (canChallenge) {
                LilloSecondaryButton(
                    stringResource(R.string.challenge_friend),
                    onChallengeFriend,
                    Modifier.padding(top = 8.dp).testTag("challenge_friend"),
                    contentColor = Kitchen.Ink
                )
            }
            TextButton(onClick = onHome, modifier = Modifier.align(Alignment.CenterHorizontally).testTag("home")) {
                Text(stringResource(R.string.home), color = Kitchen.Muted)
            }
        }
    ) {
        Column(
            Modifier.fillMaxWidth().weight(1f).verticalScroll(rememberScrollState()),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center
        ) {
            GameScene(
                remember { CaughtWorld },
                sprites,
                Modifier.fillMaxWidth(
                    if (isShortScreen()) 0.6f else 1f
                ).aspectRatio(2.4f).clip(RoundedCornerShape(20.dp)),
                skin = skin,
                kidSkin = kidSkin
            )
            Text(
                stringResource(R.string.caught),
                style = MaterialTheme.typography.displayMedium,
                fontWeight = FontWeight.Black,
                color = Kitchen.Shout,
                textAlign = TextAlign.Center
            )
            if (result.daily) {
                Text(
                    stringResource(R.string.daily) + streakLabel(result.streak),
                    color = Kitchen.Muted,
                    fontWeight = FontWeight.Bold,
                    modifier = Modifier.testTag("daily_result")
                )
            }
            Text(
                stringResource(R.string.your_score, formatScore(result.score)),
                style = MaterialTheme.typography.headlineMedium,
                fontWeight = FontWeight.Bold,
                color = Kitchen.Ink,
                modifier = Modifier.padding(top = 16.dp).testTag("final_score")
            )
            Text(
                stringResource(
                    R.string.run_stats,
                    pluralStringResource(R.plurals.croquetas_count, result.croquetas, result.croquetas),
                    pluralStringResource(R.plurals.near_misses, result.nearMisses, result.nearMisses)
                ),
                color = Kitchen.Muted,
                modifier = Modifier.padding(top = 4.dp).testTag("run_stats")
            )
            if (result.golden > 0) {
                Text(
                    "🥇 " + pluralStringResource(R.plurals.golden_found, result.golden, result.golden),
                    color = Kitchen.Shout,
                    fontWeight = FontWeight.Bold,
                    modifier = Modifier.padding(top = 4.dp).testTag("golden_found")
                )
            }
            val verdict = when {
                challenge != null && result.score > challenge -> stringResource(R.string.challenge_won)
                challenge != null && result.score == challenge -> stringResource(R.string.challenge_tie)
                challenge != null -> stringResource(R.string.challenge_lost, formatScore(challenge))
                result.record -> stringResource(R.string.new_record)
                else -> null
            }
            if (verdict != null) {
                Text(
                    verdict,
                    style = MaterialTheme.typography.titleLarge,
                    color = Kitchen.GreenText,
                    fontWeight = FontWeight.Bold,
                    textAlign = TextAlign.Center,
                    modifier = Modifier.padding(top = 12.dp).testTag("verdict")
                )
            }
            for (errand in result.errands) {
                Text(
                    stringResource(R.string.errand_done, LocalResources.current.errandText(errand)),
                    color = Kitchen.GreenText,
                    fontWeight = FontWeight.Bold,
                    textAlign = TextAlign.Center,
                    modifier = Modifier.padding(top = 8.dp).testTag("errand_done")
                )
            }
            for (recipe in result.newRecipes) {
                Text(
                    "📖 " + stringResource(R.string.recipe_unlocked, stringResource(recipe.recipeLabel)),
                    style = MaterialTheme.typography.titleMedium,
                    color = Kitchen.Shout,
                    fontWeight = FontWeight.Bold,
                    textAlign = TextAlign.Center,
                    modifier = Modifier.padding(top = 12.dp).testTag("recipe_unlocked")
                )
            }
            if (result.outfit != null) {
                UnlockedRow(
                    announce = stringResource(R.string.outfit_unlocked, stringResource(result.outfit.label)),
                    tag = "outfit_unlocked",
                    worn = kidSkin == result.outfit,
                    wearing = stringResource(R.string.outfit_wearing),
                    wearingTag = "wearing_outfit",
                    wear = stringResource(R.string.outfit_wear),
                    wearTag = "wear_outfit",
                    onWear = { onWearOutfit(result.outfit) }
                )
            }
            if (result.unlocked != null) {
                UnlockedRow(
                    announce = stringResource(R.string.skin_unlocked, stringResource(result.unlocked.label)),
                    tag = "unlocked",
                    worn = skin == result.unlocked,
                    wearing = stringResource(R.string.skin_wearing),
                    wearingTag = "wearing",
                    wear = stringResource(R.string.skin_wear),
                    wearTag = "wear",
                    onWear = { onWear(result.unlocked) }
                )
                Text(
                    stringResource(R.string.skin_where),
                    color = Kitchen.Muted,
                    style = MaterialTheme.typography.bodySmall,
                    textAlign = TextAlign.Center
                )
            } else if (result.croquetasToNext != null) {
                Text(
                    pluralStringResource(R.plurals.skin_next, result.croquetasToNext, result.croquetasToNext),
                    color = Kitchen.Muted,
                    textAlign = TextAlign.Center,
                    modifier = Modifier.padding(top = 12.dp)
                )
            }
        }
    }
}

/** Something the run unlocked: [announce] it, then "wearing it" if [worn], or a button to wear it now. */
@Composable
private fun UnlockedRow(
    announce: String,
    tag: String,
    worn: Boolean,
    wearing: String,
    wearingTag: String,
    wear: String,
    wearTag: String,
    onWear: () -> Unit
) = Column(horizontalAlignment = Alignment.CenterHorizontally) {
    Text(
        "🎉 $announce",
        style = MaterialTheme.typography.titleMedium,
        color = Kitchen.Shout,
        fontWeight = FontWeight.Bold,
        textAlign = TextAlign.Center,
        modifier = Modifier.padding(top = 12.dp).testTag(tag)
    )
    if (worn) {
        Text(
            "✓ $wearing",
            color = Kitchen.GreenText,
            fontWeight = FontWeight.Bold,
            modifier = Modifier.padding(top = 4.dp).testTag(wearingTag)
        )
    } else {
        TextButton(onClick = onWear, modifier = Modifier.testTag(wearTag)) {
            Text(wear, color = Kitchen.GreenText, fontWeight = FontWeight.Bold)
        }
    }
}
