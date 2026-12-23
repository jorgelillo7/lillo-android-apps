package com.jorgelillo.core.platform

import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.core.content.FileProvider
import java.io.File
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/** Opens the share sheet with plain text (a message, a link). */
fun Context.shareText(text: String, chooserTitle: String? = null) {
    val send = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text)
    startActivity(Intent.createChooser(send, chooserTitle))
}

/**
 * What another app handed over: an opened link (ACTION_VIEW, e.g. a share link or App Link) or
 * text shared to this app (ACTION_SEND). Null for a plain launch, and for an app reopened from
 * Recents: Android hands it the task's first intent again, whose link was already taken. An app
 * that keeps nothing of a link asks for it with [againFromRecents].
 */
fun Intent?.sharedText(againFromRecents: Boolean = false): String? = when {
    this == null -> null
    !againFromRecents && flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0 -> null
    action == Intent.ACTION_VIEW -> dataString
    action == Intent.ACTION_SEND -> getStringExtra(Intent.EXTRA_TEXT)
    else -> null
}

/**
 * Hands [take] each link opened or text shared to this activity ([sharedText]), once: the intent that
 * launched it, not again when it is recreated ([savedInstanceState]), and every one that arrives later.
 * Call it from `onCreate`.
 */
fun ComponentActivity.onSharedText(
    savedInstanceState: Bundle?,
    againFromRecents: Boolean = false,
    take: (String) -> Unit
) {
    if (savedInstanceState == null) intent.sharedText(againFromRecents)?.let(take)
    addOnNewIntentListener { it.sharedText(againFromRecents)?.let(take) }
}

/** A file in the cache folder that [shareFile] can hand to other apps. Overwritten each time. */
fun Context.sharedCacheFile(name: String): File = File(File(cacheDir, "shared").apply { mkdirs() }, name)

/** Opens the share sheet with a file from [sharedCacheFile] (an image, a CSV…) and optional text. */
fun Context.shareFile(file: File, mimeType: String, text: String? = null, subject: String? = null) {
    val uri = FileProvider.getUriForFile(this, "$packageName.files", file)
    val send = Intent(Intent.ACTION_SEND)
        .setType(mimeType)
        .putExtra(Intent.EXTRA_STREAM, uri)
        .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
    text?.let { send.putExtra(Intent.EXTRA_TEXT, it) }
    subject?.let { send.putExtra(Intent.EXTRA_SUBJECT, it) }
    startActivity(Intent.createChooser(send, null))
}

/** Opens the share sheet with [bitmap] as a PNG named [name] (a [sharedCacheFile]) and optional text. */
fun Context.shareImage(bitmap: Bitmap, name: String, text: String? = null, subject: String? = null) {
    val file = sharedCacheFile(name)
    bitmap.writePng(file)
    shareFile(file, "image/png", text = text, subject = subject)
}

/**
 * [shareImage] for a picture that takes long to make: [draw] and the PNG encoding run off the
 * calling thread, and the share sheet opens once the file is written.
 */
suspend fun Context.shareImage(name: String, text: String? = null, subject: String? = null, draw: () -> Bitmap) {
    val file = withContext(Dispatchers.Default) { sharedCacheFile(name).also { draw().writePng(it) } }
    shareFile(file, "image/png", text = text, subject = subject)
}

private fun Bitmap.writePng(file: File) = file.outputStream().use { compress(Bitmap.CompressFormat.PNG, 100, it) }
