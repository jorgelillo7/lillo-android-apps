package com.jorgelillo.penultima

import android.content.Intent
import android.net.Uri
import androidx.browser.customtabs.CustomTabsCallback
import androidx.browser.customtabs.CustomTabsClient
import androidx.core.net.toUri
import com.google.androidbrowserhelper.trusted.LauncherActivity
import com.google.androidbrowserhelper.trusted.TwaLauncher

/**
 * Opens the page full screen in the phone's browser, as a Trusted Web Activity: the start page from
 * the icon, a table from its link. With no connection, or no browser able to show it, it says so
 * on [NoticeActivity] instead of leaving a browser error on screen.
 */
class MainActivity : LauncherActivity() {
    override fun shouldLaunchImmediately(): Boolean {
        if (isOnline()) return true
        startActivity(NoticeActivity.intent(this, Notice.Offline, intent.dataString))
        finish()
        return false
    }

    override fun getUrlForIntent(intent: Intent): Uri? = intent.dataString?.let { WebPage.addressFor(it).toUri() }

    /**
     * A plain callback, not the library's `QualityEnforcer`, which stops the app on purpose when the
     * browser reports a page that failed to load: a lost connection must not read as a crash.
     */
    override fun getCustomTabsCallback(): CustomTabsCallback = CustomTabsCallback()

    /** A Custom Tab, or the browser itself, when it cannot run full screen; [NoticeActivity] with no browser. */
    override fun getFallbackStrategy(): TwaLauncher.FallbackStrategy =
        TwaLauncher.FallbackStrategy { context, builder, provider, done ->
            val browser = provider ?: CustomTabsClient.getPackageName(context, null)
            if (browser != null) {
                TwaLauncher.CCT_FALLBACK_STRATEGY.launch(context, builder, browser, done)
            } else {
                context.startActivity(NoticeActivity.intent(context, Notice.NoBrowser, builder.uri.toString()))
                done?.run()
            }
        }
}
