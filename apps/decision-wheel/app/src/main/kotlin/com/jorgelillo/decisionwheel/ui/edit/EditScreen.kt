package com.jorgelillo.decisionwheel.ui.edit

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.consumeWindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.wrapContentHeight
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.Close
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.unit.dp
import com.jorgelillo.core.designsystem.LilloConfirmDialog
import com.jorgelillo.core.designsystem.R as CoreR
import com.jorgelillo.core.designsystem.isShortScreen
import com.jorgelillo.core.designsystem.rememberLeaveGuard
import com.jorgelillo.decisionwheel.R
import com.jorgelillo.decisionwheel.domain.OptionList
import com.jorgelillo.decisionwheel.domain.Wheel
import com.jorgelillo.decisionwheel.ui.wheel.segmentColors

@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun EditScreen(
    initial: Wheel,
    isNew: Boolean,
    onSave: (Wheel) -> Unit,
    onDelete: () -> Unit,
    onBack: () -> Unit
) {
    var name by rememberSaveable { mutableStateOf(initial.name) }
    var options by rememberSaveable { mutableStateOf(initial.options) }
    var draft by rememberSaveable { mutableStateOf("") }
    var chances by rememberSaveable { mutableStateOf(initial.chances) }

    // The option being changed in its row, and what it reads so far.
    var editing by rememberSaveable { mutableStateOf<String?>(null) }
    var edited by rememberSaveable { mutableStateOf("") }

    // The field being typed in: when the screen is recreated (a fold, a turn) the focus is asked for there,
    // and on the option just tapped. Asked for only until a field has it: a row is drawn anew whenever it
    // scrolls back into the list, and must not take the focus from the one being typed in by then.
    var typingIn by rememberSaveable { mutableStateOf<EditorFocus?>(null) }
    var focusOn by remember { mutableStateOf(typingIn) }
    fun hasFocus(field: EditorFocus) {
        typingIn = field
        focusOn = null
    }
    val list = rememberLazyListState()
    var confirmDelete by rememberSaveable { mutableStateOf(false) }
    // What is still in a field counts, so Save keeps it without a tap on Add or Done.
    val current = editing?.let { OptionList.rename(options, it, edited) } ?: options
    val cleanOptions = (current + OptionList.parse(draft)).map { it.trim() }.filter { it.isNotEmpty() }.distinct()
    val cleanChances = editing?.let { moveChances(chances, it, edited, options) } ?: chances
    val valid = name.isNotBlank() && cleanOptions.size >= 2

    val guard = rememberLeaveGuard(
        ask = name != initial.name || current != initial.options || draft.isNotBlank() ||
            cleanChances != initial.chances,
        onBack = onBack
    )

    fun addOptions(text: String) {
        options = (options + OptionList.parse(text)).distinct()
        draft = ""
    }

    fun finishEditing() {
        val old = editing ?: return
        chances = moveChances(chances, old, edited, options)
        options = OptionList.rename(options, old, edited)
        editing = null
        if (typingIn == EditorFocus.OPTION) typingIn = null
    }

    KeepWholeWhileTyping(
        list,
        when (typingIn) {
            null -> null
            EditorFocus.NAME -> 0
            EditorFocus.NEW_OPTION -> 1
            EditorFocus.OPTION -> options.indexOf(editing).takeIf { it >= 0 }?.let { FIRST_OPTION + it }
        }
    )

    Scaffold(
        containerColor = MaterialTheme.colorScheme.background,
        topBar = {
            TopAppBar(
                title = { Text(stringResource(if (isNew) R.string.edit_title_new else R.string.edit_title)) },
                navigationIcon = {
                    IconButton(onClick = { guard(onBack) }, modifier = Modifier.testTag("back")) {
                        Icon(
                            Icons.AutoMirrored.Filled.ArrowBack,
                            contentDescription = stringResource(CoreR.string.lillo_back)
                        )
                    }
                },
                actions = {
                    TextButton(
                        onClick = {
                            onSave(
                                initial.copy(
                                    name = name.trim(),
                                    options = cleanOptions,
                                    chances = cleanChances.filterKeys { it in cleanOptions }
                                )
                            )
                        },
                        enabled = valid,
                        modifier = Modifier.testTag("save")
                    ) {
                        Text(stringResource(R.string.edit_save), fontWeight = FontWeight.Bold)
                    }
                },
                // Sideways every bit of height is for what is above the keyboard.
                expandedHeight = if (isShortScreen()) 48.dp else TopAppBarDefaults.TopAppBarExpandedHeight,
                colors = TopAppBarDefaults.topAppBarColors(containerColor = Color.Transparent)
            )
        }
    ) { padding ->
        val colors = segmentColors(options.size)
        // All of it scrolls, the fields above too: on a phone sideways the keyboard leaves room for little
        // more than the option being changed.
        LazyColumn(
            state = list,
            modifier = Modifier.fillMaxSize()
                .padding(padding)
                .consumeWindowInsets(padding) // the navigation bar is under the keyboard, not on top of it
                .imePadding()
                .padding(horizontal = 20.dp)
        ) {
            item(key = "name") {
                EditorField(
                    name,
                    { name = it },
                    takeFocus = focusOn == EditorFocus.NAME,
                    onFocus = { hasFocus(EditorFocus.NAME) },
                    label = { Text(stringResource(R.string.edit_name)) },
                    isError = name.isBlank(),
                    supportingText = { if (name.isBlank()) Text(stringResource(R.string.edit_need_name)) },
                    modifier = Modifier.fillMaxWidth().testTag("name")
                )
            }
            item(key = "add") {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    EditorField(
                        draft,
                        // A pasted list has line breaks no key can type here: its options go straight in.
                        { if ('\n' in it) addOptions(it) else draft = it },
                        takeFocus = focusOn == EditorFocus.NEW_OPTION,
                        onFocus = { hasFocus(EditorFocus.NEW_OPTION) },
                        label = { Text(stringResource(R.string.edit_add_option)) },
                        keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                        keyboardActions = KeyboardActions(onDone = { addOptions(draft) }),
                        modifier = Modifier.weight(1f).testTag("new_option")
                    )
                    Spacer(Modifier.padding(4.dp))
                    Button(
                        onClick = { addOptions(draft) },
                        enabled = draft.isNotBlank(),
                        colors = ButtonDefaults.buttonColors(
                            containerColor = MaterialTheme.colorScheme.secondary,
                            contentColor = MaterialTheme.colorScheme.onSecondary
                        )
                    ) { Text(stringResource(R.string.edit_add)) }
                }
            }
            item(key = "notes") {
                Column {
                    if (cleanOptions.size < 2) {
                        Text(
                            stringResource(R.string.edit_need_two),
                            color = MaterialTheme.colorScheme.error,
                            style = MaterialTheme.typography.bodySmall
                        )
                    }
                    if (options.isNotEmpty()) {
                        Text(
                            stringResource(R.string.edit_chances_hint),
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            style = MaterialTheme.typography.bodySmall,
                            modifier = Modifier.padding(top = 6.dp)
                        )
                    }
                    Spacer(Modifier.height(8.dp))
                }
            }
            itemsIndexed(options, key = { _, option -> "option:$option" }) { i, option ->
                Row(
                    Modifier.fillMaxWidth().padding(vertical = 2.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    androidx.compose.foundation.Canvas(Modifier.padding(end = 12.dp).height(12.dp).padding(0.dp)) {
                        drawCircle(colors[i], radius = 6.dp.toPx())
                    }
                    if (option == editing) {
                        EditorField(
                            edited,
                            { edited = it },
                            takeFocus = focusOn == EditorFocus.OPTION,
                            onFocus = { hasFocus(EditorFocus.OPTION) },
                            keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                            keyboardActions = KeyboardActions(onDone = { finishEditing() }),
                            modifier = Modifier.weight(1f).testTag("option_text")
                        )
                    } else {
                        Text(
                            option,
                            Modifier
                                .weight(1f)
                                .clickable {
                                    finishEditing()
                                    editing = option
                                    edited = option
                                    focusOn = EditorFocus.OPTION
                                }
                                .heightIn(min = 48.dp)
                                .wrapContentHeight()
                                .padding(start = 12.dp)
                                .testTag("option_$i")
                        )
                    }
                    val times = chances[option] ?: 1
                    val spoken = stringResource(R.string.edit_chances_spoken, option, times)
                    TextButton(
                        onClick = {
                            val next = times % Wheel.MAX_CHANCES + 1
                            chances = if (next == 1) chances - option else chances + (option to next)
                        },
                        modifier = Modifier.testTag("chances_$i").semantics { contentDescription = spoken }
                    ) {
                        Text(
                            stringResource(R.string.edit_chances, times),
                            fontWeight = if (times > 1) FontWeight.Black else FontWeight.Normal
                        )
                    }
                    IconButton(onClick = {
                        if (editing == option) {
                            editing = null
                            if (typingIn == EditorFocus.OPTION) typingIn = null
                        }
                        options = options - option
                        chances = chances - option
                    }) {
                        Icon(Icons.Filled.Close, contentDescription = stringResource(R.string.edit_remove, option))
                    }
                }
            }
            if (!isNew) {
                item {
                    TextButton(
                        onClick = { confirmDelete = true },
                        modifier = Modifier.padding(top = 16.dp).testTag("delete")
                    ) {
                        Text(stringResource(R.string.edit_delete), color = MaterialTheme.colorScheme.error)
                    }
                }
            }
        }
    }

    if (confirmDelete) {
        LilloConfirmDialog(
            text = stringResource(R.string.edit_delete_confirm),
            confirmLabel = stringResource(R.string.edit_delete),
            tag = "delete_confirm",
            onConfirm = onDelete,
            onDismiss = { confirmDelete = false }
        )
    }
}

/** The list's rows before the options: the name, the new option and the notes. */
private const val FIRST_OPTION = 3

/** [chances] with those of [old] under its new name, when [OptionList.rename] takes it. */
private fun moveChances(chances: Map<String, Int>, old: String, new: String, options: List<String>): Map<String, Int> {
    val times = chances[old] ?: return chances
    val renamed = OptionList.rename(options, old, new)[options.indexOf(old)]
    return chances - old + (renamed to times)
}
