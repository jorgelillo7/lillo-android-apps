package com.jorgelillo.core.designsystem

import androidx.activity.compose.BackHandler
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource

/**
 * One question before something that cannot be undone: [confirmLabel] names what is lost ("Delete
 * pack"), "Cancel" keeps it. Test tags: [tag] for the confirm button and `<tag>_cancel`.
 */
@Composable
fun LilloConfirmDialog(text: String, confirmLabel: String, tag: String, onConfirm: () -> Unit, onDismiss: () -> Unit) {
    AlertDialog(
        onDismissRequest = onDismiss,
        modifier = TestTagsAsResourceIds,
        text = { Text(text) },
        confirmButton = {
            TextButton(onClick = onConfirm, modifier = TestTagsAsResourceIds.testTag(tag)) {
                Text(confirmLabel, color = MaterialTheme.colorScheme.error)
            }
        },
        dismissButton = {
            TextButton(onClick = onDismiss, modifier = TestTagsAsResourceIds.testTag("${tag}_cancel")) {
                Text(stringResource(R.string.lillo_cancel))
            }
        }
    )
}

/**
 * Leaving a screen that would lose something. While [ask] is on, the system's back asks first and
 * then runs [onBack]; call the returned function for the screen's own ways out, with where each
 * goes. By default the question is an editor's: discard the changes?
 */
@Composable
fun rememberLeaveGuard(
    ask: Boolean,
    onBack: () -> Unit,
    text: String = stringResource(R.string.lillo_discard_text),
    confirmLabel: String = stringResource(R.string.lillo_discard),
    tag: String = "discard"
): (leave: () -> Unit) -> Unit {
    // Not saveable: a screen left with the question open must not ask it again when it comes back.
    var leaving by remember { mutableStateOf<(() -> Unit)?>(null) }
    BackHandler(enabled = ask) { leaving = onBack }
    leaving?.let { leave ->
        LilloConfirmDialog(
            text = text,
            confirmLabel = confirmLabel,
            tag = tag,
            onConfirm = {
                // Once: a second tap before the dialog goes would leave two screens.
                if (leaving != null) {
                    leaving = null
                    leave()
                }
            },
            onDismiss = { leaving = null }
        )
    }
    return { leave -> if (ask) leaving = leave else leave() }
}
