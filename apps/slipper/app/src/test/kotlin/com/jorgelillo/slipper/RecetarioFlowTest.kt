package com.jorgelillo.slipper

import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.assertCountEquals
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.slipper.data.Saved
import kotlinx.coroutines.runBlocking
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/**
 * The recipe book from the home screen: the recipes earned by golden croquetas show their names, the
 * rest read "???", and back returns home. One test per class: the DataStore file opens once per process.
 */
@OptIn(ExperimentalTestApi::class)
@RunWith(AndroidJUnit4::class)
@Config(sdk = [36], qualifiers = RobolectricDeviceQualifiers.Pixel7)
class RecetarioFlowTest {
    @get:Rule
    val compose = createAndroidComposeRule<MainActivity>()

    private fun shown(tag: String) = compose.onAllNodes(hasTestTag(tag)).fetchSemanticsNodes().isNotEmpty()

    @Test
    fun theRecipeBookShowsTheEarnedRecipesAndHidesTheRest() {
        runBlocking {
            (compose.activity.application as SlipperApplication).store.update { Saved(golden = 7, recipes = 2) }
        }
        compose.waitUntil(5_000) { shown("recetario") }
        compose.onNodeWithTag("recetario").performClick()
        compose.waitUntil(5_000) { shown("recipe_0") }

        val resources = compose.activity.resources
        compose.onNodeWithText(resources.getString(R.string.recipe_croquetas)).assertExists()
        compose.onNodeWithText(resources.getString(R.string.recipe_tortilla)).assertExists()
        compose.onNodeWithText(resources.getString(R.string.recipe_cocido)).assertDoesNotExist()
        compose.onAllNodesWithText(resources.getString(R.string.recipe_unknown)).assertCountEquals(10)

        compose.onNodeWithTag("back").performClick()
        compose.waitUntil(5_000) { shown("recetario") }
    }
}
