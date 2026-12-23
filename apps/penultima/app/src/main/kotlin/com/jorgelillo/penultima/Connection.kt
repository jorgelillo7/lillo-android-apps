package com.jorgelillo.penultima

import android.content.Context
import android.net.ConnectivityManager
import android.net.NetworkCapabilities

/**
 * Whether the phone has a network that reaches the internet. With no way to know, it says yes.
 *
 * It asks about every network, not the app's own default one: this app has no INTERNET permission
 * (the browser loads the page), so the phone tells it that it has no network at all.
 */
internal fun Context.isOnline(): Boolean {
    val manager = getSystemService(ConnectivityManager::class.java) ?: return true
    @Suppress("DEPRECATION") // No other call lists the networks at once; the callback is in NoticeActivity.
    return manager.allNetworks.any {
        manager.getNetworkCapabilities(it)?.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) == true
    }
}
