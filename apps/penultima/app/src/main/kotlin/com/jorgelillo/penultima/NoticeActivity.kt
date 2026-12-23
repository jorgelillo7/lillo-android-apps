package com.jorgelillo.penultima

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.ui.Modifier
import androidx.core.net.toUri
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.designsystem.TestTagsAsResourceIds
import com.jorgelillo.penultima.ui.NoticeScreen
import com.jorgelillo.penultima.ui.PenultimaStyle

/** Why the page is not on screen. */
enum class Notice { Offline, NoBrowser }

/**
 * The app's only screen of its own: what is missing for the page to open, and a way to try again.
 * Without a connection it goes on by itself when one comes back.
 */
class NoticeActivity : ComponentActivity() {
    private var waiting: ConnectivityManager.NetworkCallback? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge(SystemBarStyle.dark(Color.TRANSPARENT), SystemBarStyle.dark(Color.TRANSPARENT))
        super.onCreate(savedInstanceState)
        val notice = Notice.entries[intent.getIntExtra(EXTRA_NOTICE, 0).coerceIn(Notice.entries.indices)]
        val store = Intent(Intent.ACTION_VIEW, CHROME_IN_STORE.toUri())
        val hasStore = store.resolveActivity(packageManager) != null
        setContent {
            LilloTheme(PenultimaStyle) {
                Box(Modifier.fillMaxSize().then(TestTagsAsResourceIds)) {
                    NoticeScreen(
                        notice = notice,
                        onTryAgain = ::open,
                        onGetChrome = if (notice == Notice.NoBrowser && hasStore) ({ show(store) }) else null
                    )
                }
            }
        }
        if (notice == Notice.Offline) waitForConnection()
    }

    override fun onDestroy() {
        waiting?.let { getSystemService(ConnectivityManager::class.java)?.unregisterNetworkCallback(it) }
        super.onDestroy()
    }

    /** Hands the link back to [MainActivity], which opens the page or comes back here. */
    private fun open() {
        if (isFinishing) return
        // Always with an address: started with none while a copy of it is still closing, the launcher ends at once.
        val address = WebPage.addressFor(intent.getStringExtra(EXTRA_LINK)).toUri()
        startActivity(Intent(this, MainActivity::class.java).setData(address).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        finish()
    }

    private fun show(intent: Intent) {
        try {
            startActivity(intent)
        } catch (_: ActivityNotFoundException) {
            // The store went away since the button was drawn: nothing to open.
        }
    }

    private fun waitForConnection() {
        val anyInternet = NetworkRequest.Builder().addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET).build()
        val callback = object : ConnectivityManager.NetworkCallback() {
            override fun onAvailable(network: Network) {
                // Asked again as the launcher will ask: an answer that differs would bounce between the two.
                runOnUiThread { if (isOnline()) open() }
            }
        }
        getSystemService(ConnectivityManager::class.java)?.registerNetworkCallback(anyInternet, callback) ?: return
        waiting = callback
    }

    companion object {
        private const val EXTRA_NOTICE = "notice"
        private const val EXTRA_LINK = "link"
        private const val CHROME_IN_STORE = "market://details?id=com.android.chrome"

        /** [link]: the address that was being opened, kept for trying again. */
        fun intent(context: Context, notice: Notice, link: String?): Intent =
            Intent(context, NoticeActivity::class.java)
                .putExtra(EXTRA_NOTICE, notice.ordinal)
                .putExtra(EXTRA_LINK, link)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    }
}
