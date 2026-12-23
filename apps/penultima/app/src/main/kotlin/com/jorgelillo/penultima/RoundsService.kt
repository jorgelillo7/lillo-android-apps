package com.jorgelillo.penultima

import android.Manifest
import android.app.Notification
import androidx.annotation.RequiresPermission
import com.google.androidbrowserhelper.trusted.DelegationService

/**
 * Shows the page's notifications as this app's own, all on one channel named by the app: the
 * browser would name it in its own words, and again in another language when the phone's changes.
 */
class RoundsService : DelegationService() {
    private val channel get() = getString(R.string.channel_rounds)

    @RequiresPermission(Manifest.permission.POST_NOTIFICATIONS)
    override fun onNotifyNotificationWithChannel(
        platformTag: String,
        platformId: Int,
        notification: Notification,
        channelName: String
    ): Boolean = super.onNotifyNotificationWithChannel(platformTag, platformId, notification, channel)

    @RequiresPermission(Manifest.permission.POST_NOTIFICATIONS)
    override fun onAreNotificationsEnabled(channelName: String): Boolean = super.onAreNotificationsEnabled(channel)
}
