package com.jorgelillo.core.designsystem

import android.widget.Toast
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalUriHandler

/**
 * Opens a web link from a tap. On a phone or profile with no app for it (a child's restricted
 * profile with no browser) it says so in a toast, where [LocalUriHandler] alone would crash.
 */
@Composable
fun rememberLinkOpener(): (String) -> Unit {
    val context = LocalContext.current
    val uriHandler = LocalUriHandler.current
    return remember(context, uriHandler) {
        { url ->
            try {
                uriHandler.openUri(url)
            } catch (_: IllegalArgumentException) {
                Toast.makeText(context, R.string.lillo_no_app_for_link, Toast.LENGTH_SHORT).show()
            }
        }
    }
}
