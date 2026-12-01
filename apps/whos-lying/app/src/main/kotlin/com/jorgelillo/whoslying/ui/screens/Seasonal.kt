package com.jorgelillo.whoslying.ui.screens

import android.text.format.DateFormat
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.jorgelillo.core.designsystem.accentEdge
import com.jorgelillo.whoslying.R
import com.jorgelillo.whoslying.domain.SeasonalPacks
import com.jorgelillo.whoslying.domain.WordPack
import com.jorgelillo.whoslying.ui.theme.Neon
import java.time.format.DateTimeFormatter

/** The "new" pill on a seasonal pack, while its season lasts. */
@Composable
internal fun NewTag(modifier: Modifier = Modifier) = Text(
    stringResource(R.string.seasonal_new),
    color = Color.White,
    style = MaterialTheme.typography.labelSmall,
    fontWeight = FontWeight.Black,
    modifier = modifier.clip(CircleShape).background(Neon.Brand).padding(horizontal = 8.dp, vertical = 2.dp)
)

/** The home's note about the seasonal pack on offer: its name, a "new" tag, its size and last day. */
@Composable
internal fun SeasonalBanner(pack: WordPack, onClick: () -> Unit, modifier: Modifier = Modifier) {
    val locale = LocalConfiguration.current.locales[0]
    val until = SeasonalPacks.seasonOf(pack.id)?.last?.let { last ->
        // A leap year takes any day; only the day and month are shown.
        DateTimeFormatter.ofPattern(
            DateFormat.getBestDateTimePattern(locale, "dMMMM"),
            locale
        ).format(last.atYear(2000))
    }
    Row(
        modifier
            .fillMaxWidth()
            .clip(MaterialTheme.shapes.large)
            .background(Neon.Card)
            .accentEdge(Neon.Brand)
            .clickable(onClick = onClick)
            .padding(horizontal = 14.dp, vertical = 10.dp)
            .testTag("seasonal_pack"),
        verticalAlignment = Alignment.CenterVertically
    ) {
        PackArt(pack, 44.dp)
        Spacer(Modifier.width(12.dp))
        Column(Modifier.weight(1f)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(
                    stringResource(R.string.seasonal_pack_title, pack.name),
                    fontWeight = FontWeight.Bold,
                    modifier = Modifier.weight(1f, fill = false)
                )
                NewTag(Modifier.padding(start = 8.dp))
            }
            val words = pack.entries.size
            Text(
                if (until != null) {
                    pluralStringResource(R.plurals.seasonal_pack_until, words, words, until)
                } else {
                    pluralStringResource(R.plurals.pack_words, words, words)
                },
                style = MaterialTheme.typography.bodySmall,
                color = Neon.Muted
            )
        }
        Text("›", style = MaterialTheme.typography.headlineMedium, color = Neon.Muted)
    }
}
