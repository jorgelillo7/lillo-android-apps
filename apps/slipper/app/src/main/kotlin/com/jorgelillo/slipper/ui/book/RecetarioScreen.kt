package com.jorgelillo.slipper.ui.book

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowRight
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.jorgelillo.core.designsystem.LilloPage
import com.jorgelillo.core.designsystem.LilloSheet
import com.jorgelillo.slipper.R
import com.jorgelillo.slipper.data.Saved
import com.jorgelillo.slipper.domain.GameConfig
import com.jorgelillo.slipper.domain.Recipe
import com.jorgelillo.slipper.ui.game.rememberGameSprites
import com.jorgelillo.slipper.ui.theme.Kitchen
import kotlin.math.min

/**
 * Grandma's recipe book: the twelve recipes, the ones not yet earned as "???". A tap on an earned one
 * opens it with how she tells it.
 */
@Composable
internal fun RecetarioScreen(saved: Saved, onBack: () -> Unit) {
    var open by rememberSaveable { mutableStateOf<Recipe?>(null) }
    LilloPage(
        title = stringResource(R.string.recetario_title),
        onBack = onBack,
        readable = true
    ) {
        Column(
            Modifier.fillMaxWidth().weight(1f).verticalScroll(rememberScrollState()),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            val toNext = GameConfig.GOLDEN_PER_RECIPE - saved.golden % GameConfig.GOLDEN_PER_RECIPE
            Text(
                if (saved.recipes >= Recipe.entries.size) {
                    stringResource(R.string.recetario_complete)
                } else {
                    pluralStringResource(R.plurals.recetario_next, toNext, toNext)
                },
                color = Kitchen.Muted,
                textAlign = TextAlign.Center,
                modifier = Modifier.fillMaxWidth().testTag("recetario_progress")
            )
            Recipe.entries.forEachIndexed { index, recipe ->
                val known = index < saved.recipes
                Row(
                    Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(16.dp))
                        .background(Kitchen.Raised.copy(alpha = if (known) 1f else 0.5f))
                        .then(if (known) Modifier.clickable { open = recipe } else Modifier)
                        .padding(horizontal = 16.dp, vertical = 12.dp)
                        .testTag("recipe_$index"),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        "${index + 1}",
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Black,
                        color = Kitchen.Muted,
                        modifier = Modifier.padding(end = 16.dp)
                    )
                    Text(
                        if (known) stringResource(recipe.label) else stringResource(R.string.recipe_unknown),
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Bold,
                        color = if (known) Kitchen.Ink else Kitchen.Muted,
                        modifier = Modifier.weight(1f)
                    )
                    if (known) {
                        Icon(
                            Icons.AutoMirrored.Filled.KeyboardArrowRight,
                            contentDescription = null,
                            tint = Kitchen.Muted
                        )
                    }
                }
            }
        }
    }
    open?.let { recipe -> LilloSheet({ open = null }, Kitchen.Raised) { RecipeCard(recipe) } }
}

/** A recipe as grandma tells it: her face, the name and her words. */
@Composable
private fun RecipeCard(recipe: Recipe) = Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
    val face = rememberGameSprites()["grandma_face"]
    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(16.dp)) {
        Canvas(Modifier.size(56.dp)) {
            val pixel = min(size.width / face.width, size.height / face.height)
            face.draw(this, (size.width - face.width * pixel) / 2, (size.height + face.height * pixel) / 2, pixel)
        }
        Text(
            stringResource(recipe.label),
            style = MaterialTheme.typography.headlineSmall,
            fontWeight = FontWeight.Black,
            color = Kitchen.Shout
        )
    }
    Text(
        stringResource(recipe.words),
        style = MaterialTheme.typography.bodyLarge,
        color = Kitchen.Ink,
        modifier = Modifier.testTag("recipe_words")
    )
}

/** How grandma tells it. */
private val Recipe.words: Int get() = when (this) {
    Recipe.CROQUETAS -> R.string.words_croquetas
    Recipe.TORTILLA -> R.string.words_tortilla
    Recipe.COCIDO -> R.string.words_cocido
    Recipe.TORRIJAS -> R.string.words_torrijas
    Recipe.FLAN -> R.string.words_flan
    Recipe.LENTEJAS -> R.string.words_lentejas
    Recipe.ROSQUILLAS -> R.string.words_rosquillas
    Recipe.ARROZ_CON_LECHE -> R.string.words_arroz_con_leche
    Recipe.GAZPACHO -> R.string.words_gazpacho
    Recipe.SALMOREJO -> R.string.words_salmorejo
    Recipe.PAELLA -> R.string.words_paella
    Recipe.MIGAS -> R.string.words_migas
}

internal val Recipe.label: Int get() = when (this) {
    Recipe.CROQUETAS -> R.string.recipe_croquetas
    Recipe.TORTILLA -> R.string.recipe_tortilla
    Recipe.COCIDO -> R.string.recipe_cocido
    Recipe.TORRIJAS -> R.string.recipe_torrijas
    Recipe.FLAN -> R.string.recipe_flan
    Recipe.LENTEJAS -> R.string.recipe_lentejas
    Recipe.ROSQUILLAS -> R.string.recipe_rosquillas
    Recipe.ARROZ_CON_LECHE -> R.string.recipe_arroz_con_leche
    Recipe.GAZPACHO -> R.string.recipe_gazpacho
    Recipe.SALMOREJO -> R.string.recipe_salmorejo
    Recipe.PAELLA -> R.string.recipe_paella
    Recipe.MIGAS -> R.string.recipe_migas
}
