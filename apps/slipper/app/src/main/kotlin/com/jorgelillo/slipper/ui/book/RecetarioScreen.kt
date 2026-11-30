package com.jorgelillo.slipper.ui.book

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.jorgelillo.core.designsystem.LilloPage
import com.jorgelillo.slipper.R
import com.jorgelillo.slipper.data.Saved
import com.jorgelillo.slipper.domain.GameConfig
import com.jorgelillo.slipper.domain.Recipe
import com.jorgelillo.slipper.ui.theme.Kitchen

/** Grandma's recipe book: the twelve recipes, the ones not yet earned as "???". */
@Composable
internal fun RecetarioScreen(saved: Saved, onBack: () -> Unit) {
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
                        .background(Kitchen.Raised.copy(alpha = if (known) 1f else 0.5f), RoundedCornerShape(16.dp))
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
                        color = if (known) Kitchen.Ink else Kitchen.Muted
                    )
                }
            }
        }
    }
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
