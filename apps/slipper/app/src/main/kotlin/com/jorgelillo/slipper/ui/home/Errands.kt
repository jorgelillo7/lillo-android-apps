package com.jorgelillo.slipper.ui.home

import android.content.res.Resources
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalResources
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.jorgelillo.slipper.R
import com.jorgelillo.slipper.domain.Errand
import com.jorgelillo.slipper.domain.ErrandKind
import com.jorgelillo.slipper.domain.Errands
import com.jorgelillo.slipper.ui.formatScore
import com.jorgelillo.slipper.ui.theme.Kitchen

/** What grandma asks for, in a line: "Eat 25 croquetas in one run". */
internal fun Resources.errandText(errand: Errand): String = when (errand.kind) {
    ErrandKind.EAT -> getQuantityString(R.plurals.errand_eat, errand.amount, errand.amount)
    ErrandKind.CLOSE_ONES -> getQuantityString(R.plurals.errand_close_ones, errand.amount, errand.amount)
    ErrandKind.SCORE -> getString(R.string.errand_score, formatScore(errand.amount))
    ErrandKind.LAST -> getQuantityString(R.plurals.errand_last, errand.amount, errand.amount)
    ErrandKind.ROOMS -> getString(if (errand.amount == 2) R.string.errand_living_room else R.string.errand_round)
}

/** " · 🔥 4 days", from the second day in a row; nothing before. */
@Composable
internal fun streakLabel(days: Int): String =
    if (days < 2) "" else " · 🔥 " + pluralStringResource(R.plurals.streak, days, days)

/** Today's three errands, a tick on those [done], and what each one is worth. */
@Composable
internal fun ErrandsCard(today: Long, done: Set<Int>, modifier: Modifier = Modifier) = Column(
    modifier
        .fillMaxWidth()
        .padding(top = 12.dp)
        .background(Kitchen.Raised, RoundedCornerShape(20.dp))
        .padding(horizontal = 16.dp, vertical = 12.dp)
        .testTag("errands"),
    verticalArrangement = Arrangement.spacedBy(6.dp)
) {
    val resources = LocalResources.current
    Text(
        stringResource(R.string.errands_title),
        style = MaterialTheme.typography.titleMedium,
        fontWeight = FontWeight.Bold,
        color = Kitchen.Ink
    )
    Errands.of(today).forEachIndexed { i, errand ->
        val ticked = i in done
        val text = resources.errandText(errand)
        val spoken = if (ticked) stringResource(R.string.errand_done, text) else text
        Row(Modifier.semantics(mergeDescendants = true) { contentDescription = spoken }.testTag("errand_$i")) {
            Text(
                if (ticked) "✓" else "○",
                color = if (ticked) Kitchen.GreenText else Kitchen.Muted,
                fontWeight = FontWeight.Black,
                modifier = Modifier.widthIn(min = 24.dp).padding(end = 8.dp).clearAndSetSemantics {}
            )
            Text(
                text,
                color = if (ticked) Kitchen.GreenText else Kitchen.Ink,
                modifier = Modifier.clearAndSetSemantics {}
            )
        }
    }
    Text(stringResource(R.string.errands_reward), color = Kitchen.Muted, style = MaterialTheme.typography.bodySmall)
}
