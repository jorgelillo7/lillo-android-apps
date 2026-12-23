package com.jorgelillo.penultima

import android.content.Context
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import org.robolectric.Shadows.shadowOf
import org.robolectric.shadows.ShadowNetworkCapabilities

/** Gives the test phone's network a connection to the internet, or takes it away. */
internal fun Context.connection(internet: Boolean) {
    val manager = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
    val capabilities = ShadowNetworkCapabilities.newInstance()
    if (internet) shadowOf(capabilities).addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
    shadowOf(manager).setNetworkCapabilities(manager.activeNetwork, capabilities)
}
