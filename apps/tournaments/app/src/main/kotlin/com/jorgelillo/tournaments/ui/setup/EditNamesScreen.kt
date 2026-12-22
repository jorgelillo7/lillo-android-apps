package com.jorgelillo.tournaments.ui.setup

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.unit.dp
import com.jorgelillo.core.designsystem.LilloBigButton
import com.jorgelillo.core.designsystem.LilloPage
import com.jorgelillo.core.designsystem.LilloSectionTitle
import com.jorgelillo.core.designsystem.isShortScreen
import com.jorgelillo.core.designsystem.rememberLeaveGuard
import com.jorgelillo.tournaments.R
import com.jorgelillo.tournaments.domain.Share
import com.jorgelillo.tournaments.domain.Stats
import com.jorgelillo.tournaments.domain.Tournament
import com.jorgelillo.tournaments.domain.Tournaments

/**
 * The names of a tournament already drawn: its own, its game's and its players'. [onSave] gets the
 * change to apply to the stored copy. Two players can't end up with one name: the hall of fame goes
 * by it.
 */
@Composable
internal fun EditNamesScreen(t: Tournament, onSave: ((Tournament) -> Tournament) -> Unit, onBack: () -> Unit) {
    var name by rememberSaveable { mutableStateOf(t.name) }
    var game by rememberSaveable { mutableStateOf(t.game) }
    var players by rememberSaveable { mutableStateOf(t.players.map { it.name }) }
    val names = t.players.map { it.id }.zip(players).toMap()
    // A field left blank keeps the old name, so that is the one another player can't take.
    val kept = players.mapIndexed { i, new -> new.ifBlank { t.players[i].name } }
    val repeated = Tournaments.repeatedName(kept)
    val edited = players != t.players.map { it.name }
    val changed = edited || name != t.name || game != t.game
    val guarded = rememberLeaveGuard(ask = changed, onBack = onBack)
    val short = isShortScreen()
    val save = @Composable {
        LilloBigButton(
            stringResource(R.string.edit_save),
            { onSave { Tournaments.rename(it, name, game, names) } },
            enabled = changed && !(edited && repeated != null),
            modifier = Modifier.testTag("save_names")
        )
    }
    LilloPage(
        title = stringResource(R.string.action_edit_names),
        onBack = { if (changed) guarded(onBack) else onBack() },
        bottom = { if (!short) save() },
        readable = true
    ) {
        LazyColumn(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            item {
                NameField(name, { name = it.take(Share.MAX_NAME) }, stringResource(R.string.setup_name), "edit_name")
            }
            item {
                NameField(game, { game = it.take(Share.MAX_GAME) }, stringResource(R.string.setup_game), "edit_game")
            }
            item { LilloSectionTitle(stringResource(R.string.edit_players)) }
            itemsIndexed(players, key = { i, _ -> t.players[i].id }) { i, player ->
                val clash = edited && repeated != null && Stats.key(kept[i]) == Stats.key(repeated)
                NameField(
                    player,
                    { new -> players = players.toMutableList().also { it[i] = new.take(Share.MAX_PLAYER_NAME) } },
                    label = t.players[i].name,
                    tag = "edit_player_${t.players[i].id}",
                    error = if (clash) stringResource(R.string.setup_duplicate, kept[i].trim()) else null
                )
            }
            if (short) item { save() }
            item { Spacer(Modifier.height(8.dp)) }
        }
    }
}

@Composable
private fun NameField(value: String, onChange: (String) -> Unit, label: String, tag: String, error: String? = null) =
    OutlinedTextField(
        value = value,
        onValueChange = onChange,
        label = { Text(label) },
        singleLine = true,
        isError = error != null,
        supportingText = error?.let { { Text(it) } },
        keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Words, imeAction = ImeAction.Next),
        modifier = Modifier.fillMaxWidth().testTag(tag)
    )
