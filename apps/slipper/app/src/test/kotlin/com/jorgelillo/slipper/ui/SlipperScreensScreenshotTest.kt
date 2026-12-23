package com.jorgelillo.slipper.ui

import android.app.Application
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollTo
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.screenshottesting.FoldableQualifiers
import com.jorgelillo.core.screenshottesting.captureLightDark
import com.jorgelillo.core.screenshottesting.captureScreenWithSheet
import com.jorgelillo.core.screenshottesting.lookName
import com.jorgelillo.slipper.data.Saved
import com.jorgelillo.slipper.domain.Cat
import com.jorgelillo.slipper.domain.Chunk
import com.jorgelillo.slipper.domain.Croqueta
import com.jorgelillo.slipper.domain.Errands
import com.jorgelillo.slipper.domain.EventKind
import com.jorgelillo.slipper.domain.Furniture
import com.jorgelillo.slipper.domain.FurnitureKind
import com.jorgelillo.slipper.domain.GameEvent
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
import com.jorgelillo.slipper.ui.book.RecetarioScreen
import com.jorgelillo.slipper.ui.game.GameScene
import com.jorgelillo.slipper.ui.game.GameScreen
import com.jorgelillo.slipper.ui.game.Hud
import com.jorgelillo.slipper.ui.game.rememberGameSprites
import com.jorgelillo.slipper.ui.game.sceneLabels
import com.jorgelillo.slipper.ui.home.HomeScreen
import com.jorgelillo.slipper.ui.over.DailyCard
import com.jorgelillo.slipper.ui.over.GameOverScreen
import com.jorgelillo.slipper.ui.over.RunResult
import com.jorgelillo.slipper.ui.over.dailyCardTexts
import com.jorgelillo.slipper.ui.theme.KitchenDark
import com.jorgelillo.slipper.ui.theme.KitchenLight
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/** The game's screens, upright and on a short landscape screen; the pixel art is part of the picture. */
@RunWith(AndroidJUnit4::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
// A bare Application: the app's own singletons have no place in a screenshot.
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7, application = Application::class)
class SlipperScreensScreenshotTest {
    @get:Rule
    val compose = createComposeRule()

    private fun shot(name: String, dark: Boolean, content: @Composable () -> Unit) =
        compose.captureLightDark(name, dark, { isDark, screen ->
            LilloTheme(if (isDark) KitchenDark else KitchenLight, screen)
        }, content = content)

    private val saved =
        Saved(
            best = 1240,
            croquetas = 210,
            dailyDay = 20_000,
            dailyBest = 860,
            skin = SlipperSkin.CHECKED,
            golden = 16,
            recipes = 5,
            kidSkin = KidSkin.PAJAMAS,
            runs = 31,
            dailyStreak = 4,
            errandsDay = 20_000,
            errandsDone = setOf(1)
        )

    private fun home(name: String, dark: Boolean = true) = shot(name, dark) {
        HomeScreen(saved, today = 20_000, challenge = 980, {}, {}, {}, {}, {}, {}, challengeSameRun = false)
    }

    /** A first launch: nothing unlocked, and the run of the day not played today. */
    private fun firstHome(name: String, dark: Boolean = true) = shot(name, dark) {
        HomeScreen(Saved(), today = 20_000, challenge = null, {}, {}, {}, {}, {}, {})
    }

    @Test fun firstHomePortrait() = firstHome("home_first")

    @Test fun firstHomePortraitLight() = firstHome("home_first", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun firstHomeLandscape() = firstHome("home_first_land")

    @Test
    @Config(qualifiers = "+land")
    fun firstHomeLandscapeLight() = firstHome("home_first_land", dark = false)

    /** Tablet in landscape: the scene on the left, the pickers and the buttons on the right. */
    @Test
    @Config(qualifiers = RobolectricDeviceQualifiers.MediumTablet)
    fun homeTablet() = home("home_tablet")

    @Test
    @Config(qualifiers = RobolectricDeviceQualifiers.MediumTablet)
    fun homeTabletLight() = home("home_tablet", dark = false)

    /** The first frame of a run: the kitchen, the HUD and the tap hint. */
    private fun run(name: String, dark: Boolean = true) = shot(name, dark) {
        GameScreen(seed = 1, target = null, daily = false, skin = SlipperSkin.CLASSIC, muted = true, sounds = null) {}
    }

    /**
     * The middle of a run, everything at once: grandma close and winding up, a slipper flying, the
     * kid in the air over a near miss, a croqueta combo popping, a power-up and the cat ahead.
     */
    private val action = World(
        seed = 0,
        time = 20.0,
        distance = 200.0,
        kid = Kid(y = 6.0, vy = 20.0, airTime = 0.2),
        gap = 12.0,
        // Chunks as long as the house makes them: each brings its wall decoration.
        chunks = (0 until 6).map { Chunk(it, 100.0 + it * 50, 150.0 + it * 50, Room.KITCHEN) },
        furniture = listOf(Furniture(FurnitureKind.CHAIR, 228.0), Furniture(FurnitureKind.TOY, 244.0)),
        croquetas = listOf(Croqueta(214.0, 14.0), Croqueta(220.0, 14.0)),
        cats = listOf(Cat(250.0)),
        powerUps = listOf(PowerUp(PowerKind.SKATES, 236.0, 9.0)),
        slippers = listOf(Slipper(203.0, SlipperKind.LOW, 80.0, spin = 0.2, passed = true)),
        eaten = 7,
        angerEaten = 7,
        bonus = 95,
        combo = 3,
        lastCroquetaAt = 19.7,
        nextThrow = 20.2,
        nextKind = SlipperKind.HIGH,
        events = listOf(
            GameEvent(19.7, EventKind.CROQUETA, 208.0, 12.0, 30),
            GameEvent(19.85, EventKind.NEAR_MISS, 203.0, 0.5, 5)
        )
    )

    private fun action(name: String, dark: Boolean = true) = shot(name, dark) {
        val sprites = rememberGameSprites()
        Box(Modifier.fillMaxSize()) {
            GameScene(action, sprites, Modifier.fillMaxSize(), skin = SlipperSkin.CLASSIC, labels = sceneLabels())
            Hud({ action }, target = null, daily = true, sprites = sprites)
        }
    }

    /** She is off screen, about to throw a high one: the warning at the left edge. */
    private fun warning(name: String, dark: Boolean = true) = shot(name, dark) {
        val sprites = rememberGameSprites()
        val w = action.copy(gap = 26.0, events = emptyList(), slippers = emptyList(), combo = 0)
        Box(Modifier.fillMaxSize()) {
            GameScene(w, sprites, Modifier.fillMaxSize(), labels = sceneLabels())
            Hud({ w }, target = 1500, daily = false, sprites = sprites)
        }
    }

    private fun result(skin: SlipperSkin?, previousBest: Int, daily: Boolean) = RunResult(
        score = 1310,
        previousBest = previousBest,
        croquetas = 23,
        nearMisses = 4,
        daily = daily,
        unlocked = skin,
        croquetasToNext = 167
    )

    private fun record(name: String, dark: Boolean = true) = shot(name, dark) {
        GameOverScreen(
            result(
                SlipperSkin.CHECKED,
                previousBest = 1240,
                daily = false
            ),
            SlipperSkin.CLASSIC,
            challenge = null,
            {
            },
            {},
            {}
        )
    }

    /** A run that unlocked a slipper still not worn: "Wear it now" and where to change it. */
    @Test fun unlockedNotWornLight() = unlocked("over_unlocked", dark = false)

    @Test fun unlockedNotWorn() = unlocked("over_unlocked")

    private fun unlocked(name: String, dark: Boolean = true) = shot(name, dark) {
        GameOverScreen(result(SlipperSkin.CHECKED, previousBest = 2000, daily = false), SlipperSkin.CLASSIC, null, {
        }, {}, {})
    }

    private fun challengeWon(name: String, dark: Boolean = true) = shot(name, dark) {
        GameOverScreen(result(null, previousBest = 2000, daily = false), SlipperSkin.BUNNY, challenge = 980, {}, {}, {})
    }

    @Test fun actionPortrait() = action("action")

    @Test fun actionPortraitLight() = action("action", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun actionLandscape() = action("action_land")

    @Test
    @Config(qualifiers = "+land")
    fun actionLandscapeLight() = action("action_land", dark = false)

    @Test fun warningPortrait() = warning("warning")

    @Test fun warningPortraitLight() = warning("warning", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun warningLandscape() = warning("warning_land")

    @Test
    @Config(qualifiers = "+land")
    fun warningLandscapeLight() = warning("warning_land", dark = false)

    @Test fun homePortrait() = home("home")

    @Test fun homePortraitLight() = home("home", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun homeLandscape() = home("home_land")

    @Test
    @Config(qualifiers = "+land")
    fun homeLandscapeLight() = home("home_land", dark = false)

    @Test fun runPortrait() = run("run")

    @Test fun runPortraitLight() = run("run", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun runLandscape() = run("run_land")

    @Test
    @Config(qualifiers = "+land")
    fun runLandscapeLight() = run("run_land", dark = false)

    @Test fun newRecord() = record("result_record")

    @Test fun newRecordLight() = record("result_record", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun newRecordLandscape() = record("result_record_land")

    @Test
    @Config(qualifiers = "+land")
    fun newRecordLandscapeLight() = record("result_record_land", dark = false)

    @Test fun challengeBeaten() = challengeWon("result_challenge_won")

    @Test fun challengeBeatenLight() = challengeWon("result_challenge_won", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun challengeBeatenLandscape() = challengeWon("result_challenge_won_land")

    @Test
    @Config(qualifiers = "+land")
    fun challengeBeatenLandscapeLight() = challengeWon("result_challenge_won_land", dark = false)

    /** Every timed power-up at once with its bar, the sandwich up, grandma watching her soap opera, a golden croqueta. */
    private fun powers(name: String, dark: Boolean = true) = shot(name, dark) {
        val sprites = rememberGameSprites()
        val w = action.copy(
            skates = 2.0,
            tupper = 3.5,
            remote = 2.5,
            shield = true,
            gap = 16.0,
            slippers = emptyList(),
            croquetas = action.croquetas + Croqueta(226.0, 16.0, golden = true),
            events = listOf(GameEvent(19.9, EventKind.GOLDEN, 212.0, 14.0, 100, far = true))
        )
        Box(Modifier.fillMaxSize()) {
            GameScene(w, sprites, Modifier.fillMaxSize(), labels = sceneLabels(), kidSkin = KidSkin.CARNIVAL)
            Hud({ w }, target = null, daily = false, sprites = sprites, kidSkin = KidSkin.CARNIVAL)
        }
    }

    private fun recetario(name: String, dark: Boolean = true) = shot(name, dark) { RecetarioScreen(saved) {} }

    /** The result of a run that found golden croquetas: a new recipe and the first outfit. */
    private fun recipe(name: String, dark: Boolean = true) = shot(name, dark) {
        GameOverScreen(
            result(null, previousBest = 2000, daily = false).copy(
                golden = 3,
                newRecipes = listOf(Recipe.TORRIJAS),
                outfit = KidSkin.PAJAMAS
            ),
            SlipperSkin.CLASSIC,
            challenge = null,
            {},
            {},
            {}
        )
    }

    private fun tie(name: String, dark: Boolean = true) = shot(name, dark) {
        GameOverScreen(result(null, previousBest = 2000, daily = false), SlipperSkin.CLASSIC, challenge = 1310, {
        }, {}, {})
    }

    private val daily = result(
        null,
        previousBest = 860,
        daily = true
    ).copy(golden = 1, day = 20_000, streak = 4, errands = Errands.of(20_000).take(1))

    /** The run of the day's result: "Share the picture" instead of the challenge button. */
    private fun dailyResult(name: String, dark: Boolean = true) = shot(name, dark) {
        GameOverScreen(daily, SlipperSkin.CLASSIC, challenge = null, {}, {}, {})
    }

    /** The picture the run of the day shares: a fixed square, the same whichever way the phone is held. */
    private fun dailyCard(name: String, dark: Boolean = true) = shot(name, dark) {
        DailyCard(dailyCardTexts(daily, 20_000), rememberGameSprites(), SlipperSkin.CHECKED, KidSkin.PAJAMAS)
    }

    @Test fun dailyResultPortrait() = dailyResult("result_daily")

    @Test fun dailyResultPortraitLight() = dailyResult("result_daily", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun dailyResultLandscape() = dailyResult("result_daily_land")

    @Test
    @Config(qualifiers = "+land")
    fun dailyResultLandscapeLight() = dailyResult("result_daily_land", dark = false)

    @Test fun dailyCardPortrait() = dailyCard("daily_card")

    @Test fun dailyCardPortraitLight() = dailyCard("daily_card", dark = false)

    /**
     * The first run's lesson: a slow low slipper in flight with "Jump it!" over it, and the sandwich
     * just picked up for the first time with what it does.
     */
    private fun lesson(name: String, dark: Boolean = true) = shot(name, dark) {
        val sprites = rememberGameSprites()
        val w = World(
            seed = 0,
            time = 2.9,
            distance = 95.0,
            gap = 18.0,
            chunks = (0 until 4).map { Chunk(it, 40.0 + it * 50, 90.0 + it * 50, Room.KITCHEN) },
            croquetas = listOf(Croqueta(112.0, 3.0), Croqueta(118.0, 3.0)),
            slippers = listOf(Slipper(84.0, SlipperKind.LOW, 50.0, spin = 0.3, lesson = true)),
            shield = true,
            throws = 1,
            nextThrow = 5.5,
            nextKind = SlipperKind.HIGH,
            lesson = true
        )
        Box(Modifier.fillMaxSize()) {
            GameScene(w, sprites, Modifier.fillMaxSize(), labels = sceneLabels())
            Hud({ w }, target = null, daily = false, sprites = sprites, tip = PowerKind.SANDWICH)
        }
    }

    @Test fun lessonPortrait() = lesson("lesson")

    @Test fun lessonPortraitLight() = lesson("lesson", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun lessonLandscape() = lesson("lesson_land")

    @Test
    @Config(qualifiers = "+land")
    fun lessonLandscapeLight() = lesson("lesson_land", dark = false)

    @Test fun powersPortrait() = powers("powers")

    @Test fun powersPortraitLight() = powers("powers", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun powersLandscape() = powers("powers_land")

    @Test
    @Config(qualifiers = "+land")
    fun powersLandscapeLight() = powers("powers_land", dark = false)

    @Test fun recetarioPortrait() = recetario("recetario")

    @Test fun recetarioPortraitLight() = recetario("recetario", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun recetarioLandscape() = recetario("recetario_land")

    @Test
    @Config(qualifiers = "+land")
    fun recetarioLandscapeLight() = recetario("recetario_land", dark = false)

    @Test fun recipeUnlocked() = recipe("result_recipe")

    @Test fun recipeUnlockedLight() = recipe("result_recipe", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun recipeUnlockedLandscape() = recipe("result_recipe_land")

    @Test
    @Config(qualifiers = "+land")
    fun recipeUnlockedLandscapeLight() = recipe("result_recipe_land", dark = false)

    @Test fun challengeTied() = tie("result_challenge_tie")

    @Test fun challengeTiedLight() = tie("result_challenge_tie", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun challengeTiedLandscape() = tie("result_challenge_tie_land")

    @Test
    @Config(qualifiers = "+land")
    fun challengeTiedLandscapeLight() = tie("result_challenge_tie_land", dark = false)

    // The largest font size Android offers: nothing may be cut off or cover the action.
    @Test
    @Config(fontScale = 2f)
    fun homeLargeFont() = home("home_font")

    @Test
    @Config(qualifiers = "+land", fontScale = 2f)
    fun homeLargeFontLandscape() = home("home_font_land")

    @Test
    @Config(fontScale = 2f)
    fun actionLargeFont() = action("action_font")

    @Test
    @Config(qualifiers = "+land", fontScale = 2f)
    fun actionLargeFontLandscape() = action("action_font_land")

    @Test
    @Config(fontScale = 2f)
    fun powersLargeFont() = powers("powers_font")

    @Test
    @Config(qualifiers = "+land", fontScale = 2f)
    fun powersLargeFontLandscape() = powers("powers_font_land")

    @Test
    @Config(fontScale = 2f)
    fun resultLargeFont() = recipe("result_recipe_font")

    @Test
    @Config(qualifiers = "+land", fontScale = 2f)
    fun resultLargeFontLandscape() = recipe("result_recipe_font_land")

    @Test
    @Config(fontScale = 2f)
    fun recetarioLargeFont() = recetario("recetario_font")

    @Test
    @Config(qualifiers = "+land", fontScale = 2f)
    fun recetarioLargeFontLandscape() = recetario("recetario_font_land")

    /** A record's picture: the same card with "New record" for its occasion. */
    private val recordRun = result(null, previousBest = 1240, daily = false).copy(day = 20_000)

    private fun recordCard(name: String, dark: Boolean = true) = shot(name, dark) {
        DailyCard(dailyCardTexts(recordRun, 20_000), rememberGameSprites(), SlipperSkin.CLASSIC, KidSkin.CLASSIC)
    }

    @Test fun recordCard() = recordCard("record_card")

    @Test fun recordCardLight() = recordCard("record_card", dark = false)

    private fun recordResult(name: String, dark: Boolean = true) = shot(name, dark) {
        GameOverScreen(recordRun, SlipperSkin.CLASSIC, challenge = null, {}, {}, {})
    }

    @Test fun recordOffersThePicture() = recordResult("result_record_picture")

    @Test
    @Config(qualifiers = "+land")
    fun recordOffersThePictureLandscape() = recordResult("result_record_picture_land")

    /** The errands, wherever the home has them: scrolled to on a phone. */
    private fun errands(name: String, dark: Boolean = true) = compose.captureLightDark(name, dark, { isDark, screen ->
        LilloTheme(if (isDark) KitchenDark else KitchenLight, screen)
    }, beforeCapture = {
        mainClock.autoAdvance = true
        onNodeWithTag("errands").performScrollTo()
        mainClock.autoAdvance = false
    }) { HomeScreen(saved, today = 20_000, challenge = null, {}, {}, {}, {}, {}, {}) }

    @Test fun homeErrands() = errands("home_errands")

    @Test fun homeErrandsLight() = errands("home_errands", dark = false)

    @Test
    @Config(qualifiers = "+land")
    fun homeErrandsLandscape() = errands("home_errands_land")

    @Test
    @Config(qualifiers = "+es", fontScale = 2f)
    fun homeErrandsLargeFont() = errands("home_errands_font")

    private fun words(name: String, dark: Boolean = true) =
        compose.captureScreenWithSheet(lookName(name, dark), { onNodeWithTag("recipe_4").performClick() }) {
            LilloTheme(if (dark) KitchenDark else KitchenLight) { RecetarioScreen(saved) {} }
        }

    @Test fun grandmasWords() = words("recipe_words")

    @Test fun grandmasWordsLight() = words("recipe_words", dark = false)

    @Test
    @Config(qualifiers = "+es-land")
    fun grandmasWordsLandscape() = words("recipe_words_land")

    @Test
    @Config(qualifiers = "+es", fontScale = 2f)
    fun grandmasWordsLargeFont() = words("recipe_words_font")

    @Test
    @Config(qualifiers = FoldableQualifiers.INNER_SQUARE)
    fun homeOnASquareInnerScreen() = home("home_fold_square")

    @Test
    @Config(qualifiers = FoldableQualifiers.OUTER_SIDEWAYS)
    fun homeOnAFoldsOuterScreenSideways() = home("home_fold_outer_land")

    @Test
    @Config(qualifiers = FoldableQualifiers.INNER_SQUARE)
    fun runOnASquareInnerScreen() = run("run_fold_square")
}
