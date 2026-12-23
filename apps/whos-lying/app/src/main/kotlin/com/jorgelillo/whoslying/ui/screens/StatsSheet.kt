package com.jorgelillo.whoslying.ui.screens

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.jorgelillo.core.designsystem.LilloConfirmDialog
import com.jorgelillo.core.designsystem.LilloSheet
import com.jorgelillo.whoslying.R
import com.jorgelillo.whoslying.domain.PlayerStats
import com.jorgelillo.whoslying.ui.theme.Neon

/** Every player's games and wins on each side, the best liars first. */
@Composable
internal fun StatsSheet(
    players: List<String>,
    stats: Map<String, PlayerStats>,
    onClear: () -> Unit,
    onDismiss: () -> Unit
) {
    var askClear by rememberSaveable { mutableStateOf(false) }
    LilloSheet(
        onDismiss = onDismiss,
        containerColor = Neon.Card,
        modifier = Modifier.testTag("stats_sheet"),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        Text(
            stringResource(R.string.stats_title),
            style = MaterialTheme.typography.headlineSmall,
            fontWeight = FontWeight.Black
        )
        if (stats.isEmpty()) {
            Text(stringResource(R.string.stats_empty), color = Neon.Muted)
        } else {
            PlayerStats.ranked(stats).forEach { (player, s) -> StatsRow(player, players, s) }
            TextButton(
                onClick = { askClear = true },
                modifier = Modifier.align(Alignment.CenterHorizontally).testTag("clear_stats")
            ) { Text(stringResource(R.string.stats_clear), color = Neon.PinkText) }
        }
    }
    if (askClear) {
        LilloConfirmDialog(
            text = stringResource(R.string.stats_clear_text),
            confirmLabel = stringResource(R.string.stats_clear),
            tag = "clear_stats_confirm",
            onConfirm = {
                askClear = false
                onClear()
            },
            onDismiss = { askClear = false }
        )
    }
}

@Composable
private fun StatsRow(player: String, players: List<String>, stats: PlayerStats) {
    Row(Modifier.fillMaxWidth().testTag("stats_$player"), verticalAlignment = Alignment.CenterVertically) {
        Avatar(player, players, 40.dp)
        Column(Modifier.weight(1f).padding(start = 14.dp)) {
            Text(player, style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            listOfNotNull(
                stringResource(R.string.stats_impostor, stats.impostor, stats.impostorWins, stats.caught)
                    .takeIf { stats.impostor > 0 }?.let { it to Neon.PinkText },
                stringResource(R.string.stats_civilian, stats.civilian, stats.civilianWins)
                    .takeIf { stats.civilian > 0 }?.let { it to Neon.TurquoiseText },
                stringResource(R.string.stats_journalist, stats.journalist, stats.journalistWins)
                    .takeIf { stats.journalist > 0 }?.let { it to Neon.AmberText }
            ).forEach { (line, color) -> Text(line, color = color, style = MaterialTheme.typography.bodyMedium) }
        }
    }
}
