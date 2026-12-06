package com.jorgelillo.core.designsystem

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.unit.dp

/**
 * Paste a share link (or the whole chat message with one) sent from another phone. [title] says
 * what comes in, [placeholder] shows the link's shape; [onImport] gets the pasted text as it is.
 * Test tags: `<tagPrefix>_text` for the field and `<tagPrefix>_ok` for the button.
 */
@Composable
fun LilloPasteLinkDialog(
    title: String,
    placeholder: String,
    onImport: (String) -> Unit,
    onDismiss: () -> Unit,
    tagPrefix: String = "import"
) {
    var text by rememberSaveable { mutableStateOf("") }
    AlertDialog(
        onDismissRequest = onDismiss,
        modifier = TestTagsAsResourceIds,
        title = { Text(title) },
        text = {
            Column {
                Text(stringResource(R.string.lillo_import_body))
                Spacer(Modifier.height(12.dp))
                OutlinedTextField(
                    value = text,
                    onValueChange = { text = it },
                    placeholder = { Text(placeholder) },
                    maxLines = 4,
                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                    modifier = Modifier.fillMaxWidth().testTag("${tagPrefix}_text")
                )
            }
        },
        confirmButton = {
            TextButton(
                onClick = { onImport(text) },
                enabled = text.isNotBlank(),
                modifier = Modifier.testTag("${tagPrefix}_ok")
            ) {
                Text(stringResource(R.string.lillo_import))
            }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.lillo_cancel)) } }
    )
}
