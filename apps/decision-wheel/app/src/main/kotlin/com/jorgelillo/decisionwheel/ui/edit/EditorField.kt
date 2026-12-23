package com.jorgelillo.decisionwheel.ui.edit

import androidx.compose.foundation.MutatePriority
import androidx.compose.foundation.lazy.LazyListState
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.OutlinedTextField
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshotFlow
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.focus.onFocusChanged
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.platform.LocalWindowInfo
import androidx.compose.ui.text.TextRange
import androidx.compose.ui.text.input.TextFieldValue
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.collectLatest
import kotlinx.coroutines.flow.first

/** The editor's text fields: one of them at a time has the keyboard. */
internal enum class EditorFocus { NAME, NEW_OPTION, OPTION }

/**
 * One of the editor's lines of text, its caret after what it holds when it opens. With [takeFocus] it asks
 * for the focus and the keyboard as soon as its window can have them; [onFocus] says it got the focus,
 * asked for or by a tap.
 */
@Composable
internal fun EditorField(
    text: String,
    onText: (String) -> Unit,
    takeFocus: Boolean,
    onFocus: () -> Unit,
    modifier: Modifier = Modifier,
    label: (@Composable () -> Unit)? = null,
    supportingText: (@Composable () -> Unit)? = null,
    isError: Boolean = false,
    keyboardOptions: KeyboardOptions = KeyboardOptions.Default,
    keyboardActions: KeyboardActions = KeyboardActions.Default
) {
    var typed by rememberSaveable(stateSaver = TextFieldValue.Saver) { mutableStateOf(atItsEnd(text)) }
    val requester = remember { FocusRequester() }
    val window = LocalWindowInfo.current
    val keyboard = LocalSoftwareKeyboardController.current
    val focused by rememberUpdatedState(onFocus)
    LaunchedEffect(takeFocus) {
        if (takeFocus) {
            // A window that has just been created gets no keyboard until it has the focus itself.
            snapshotFlow { window.isWindowFocused }.first { it }
            requester.requestFocus()
            keyboard?.show()
        }
    }
    OutlinedTextField(
        value = if (typed.text == text) typed else atItsEnd(text),
        onValueChange = {
            typed = it
            if (it.text != text) onText(it.text)
        },
        label = label,
        singleLine = true,
        isError = isError,
        supportingText = supportingText,
        keyboardOptions = keyboardOptions,
        keyboardActions = keyboardActions,
        modifier = modifier.focusRequester(requester).onFocusChanged { if (it.isFocused) focused() }
    )
}

private fun atItsEnd(text: String) = TextFieldValue(text, TextRange(text.length))

/**
 * Keeps the item at [index] whole on screen while it is typed in: once when it changes, and whenever the
 * list gets lower, as when the keyboard opens over it. Compose alone brings only the caret into view.
 */
@Composable
internal fun KeepWholeWhileTyping(list: LazyListState, index: Int?) {
    LaunchedEffect(list, index) {
        if (index == null) return@LaunchedEffect
        var height = Int.MAX_VALUE
        snapshotFlow { list.layoutInfo.viewportSize.height }.collectLatest {
            val lower = it < height
            height = it
            if (lower && it > 0) {
                list.showWhole(index)
                // And once more when the keyboard, and Compose's own scroll to the caret, have settled.
                delay(SETTLE_MILLIS)
                list.showWhole(index)
            }
        }
    }
}

/** Scrolls no more than it takes to see the whole item, or its top if it is taller than the list. */
private suspend fun LazyListState.showWhole(index: Int) {
    if (layoutInfo.visibleItemsInfo.none { it.index == index }) scrollToItem(index)
    val item = layoutInfo.visibleItemsInfo.firstOrNull { it.index == index } ?: return
    val below = item.offset + item.size - layoutInfo.viewportEndOffset
    val by = when {
        item.offset < 0 -> item.offset
        below > 0 -> minOf(below, item.offset)
        else -> 0
    }
    // Compose scrolls to the caret at the same time: this one is not to be cut short by it.
    if (by != 0) scroll(MutatePriority.PreventUserInput) { scrollBy(by.toFloat()) }
}

private const val SETTLE_MILLIS = 300L
