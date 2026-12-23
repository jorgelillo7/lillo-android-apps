package com.jorgelillo.penultima

import android.app.Application
import android.content.ComponentName
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ActivityInfo
import android.content.pm.ApplicationInfo
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.content.pm.ResolveInfo
import android.content.pm.ServiceInfo
import android.net.Uri
import androidx.browser.customtabs.CustomTabsService
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import kotlin.test.assertEquals
import kotlin.test.assertNotNull
import kotlin.test.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.Shadows.shadowOf

/** What the launcher does with what the phone has: a connection or none, a browser or none. */
@RunWith(AndroidJUnit4::class)
class LaunchTest {
    private val app = ApplicationProvider.getApplicationContext<Application>()
    private val table = "https://penultima.jorgelillo.workers.dev/m/aB3_dE6-hI9kL2nO5qR8tU"

    @Before
    fun online() = app.connection(true)

    /** Installs a browser; with [customTabs] it also offers the Custom Tabs service. */
    private fun browser(name: String, customTabs: Boolean) {
        val packages = shadowOf(app.packageManager)
        packages.installPackage(
            PackageInfo().apply {
                packageName = name
                applicationInfo = ApplicationInfo().apply { packageName = name }
            }
        )
        val view = Intent(Intent.ACTION_VIEW, Uri.fromParts("http", "", null)).addCategory(Intent.CATEGORY_BROWSABLE)
        packages.addResolveInfoForIntent(
            view,
            ResolveInfo().apply {
                activityInfo = ActivityInfo().apply {
                    packageName = name
                    this.name = "$name.Main"
                    applicationInfo = ApplicationInfo().apply { packageName = name }
                }
                filter = IntentFilter(Intent.ACTION_VIEW)
            }
        )
        if (customTabs) {
            packages.addResolveInfoForIntent(
                Intent(CustomTabsService.ACTION_CUSTOM_TABS_CONNECTION),
                ResolveInfo().apply {
                    serviceInfo = ServiceInfo().apply {
                        packageName = name
                        this.name = "$name.Tabs"
                    }
                    filter = IntentFilter(CustomTabsService.ACTION_CUSTOM_TABS_CONNECTION)
                }
            )
        }
    }

    private fun launch(link: String? = null): Intent? {
        val intent = Intent(app, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        if (link != null) intent.setAction(Intent.ACTION_VIEW).setData(Uri.parse(link))
        val launcher = Robolectric.buildActivity(MainActivity::class.java, intent).setup()
        // The library counts its launchers still alive, and one left over ends the next at once.
        launcher.destroy()
        return shadowOf(app).nextStartedActivity
    }

    private fun Intent.notice() = Notice.entries[getIntExtra("notice", -1)]

    @Test
    fun `with no connection it says so and keeps the link`() {
        app.connection(false)
        val started = assertNotNull(launch(table))
        assertEquals(ComponentName(app, NoticeActivity::class.java), started.component)
        assertEquals(Notice.Offline, started.notice())
        assertEquals(table, started.getStringExtra("link"))
    }

    @Test
    fun `with no browser at all it says what is missing`() {
        val started = assertNotNull(launch())
        assertEquals(ComponentName(app, NoticeActivity::class.java), started.component)
        assertEquals(Notice.NoBrowser, started.notice())
        assertEquals(WebPage.START, started.getStringExtra("link"))
    }

    @Test
    fun `a browser that cannot run it full screen opens the page itself`() {
        browser("org.example.browser", customTabs = false)
        val started = assertNotNull(launch(table))
        assertEquals("org.example.browser", started.`package`)
        assertEquals(table, started.dataString)
    }

    @Test
    fun `a link to another address of the site opens the start page`() {
        browser("org.example.browser", customTabs = false)
        val started = assertNotNull(launch("https://penultima.jorgelillo.workers.dev/api/m/aB3_dE6-hI9kL2nO5qR8tU"))
        assertEquals(WebPage.START, started.dataString)
    }

    @Test
    fun `the start page is the one address written in two places`() {
        assertEquals(WebPage.START, app.getString(R.string.web_page_url))
        assertTrue(WebPage.HOST in app.getString(R.string.asset_statements))
    }

    @Test
    fun `the app takes the start page and table links, and no other address`() {
        fun taken(link: String) = app.packageManager.queryIntentActivities(
            Intent(
                Intent.ACTION_VIEW,
                Uri.parse(link)
            ).addCategory(Intent.CATEGORY_BROWSABLE).setPackage(app.packageName),
            PackageManager.MATCH_DEFAULT_ONLY
        ).isNotEmpty()

        assertTrue(taken("https://penultima.jorgelillo.workers.dev/"))
        assertTrue(taken(table))
        for (other in listOf("/api/m/x", "/.well-known/assetlinks.json", "/sw.js", "/manifest.webmanifest")) {
            assertTrue(!taken("https://penultima.jorgelillo.workers.dev$other"), other)
        }
        assertTrue(!taken("https://example.com/m/aB3_dE6-hI9kL2nO5qR8tU"))
        assertTrue(!taken("http://penultima.jorgelillo.workers.dev/m/aB3_dE6-hI9kL2nO5qR8tU"))
    }

    @Test
    fun `the notification service is the one the browser looks for, with the app's icon`() {
        val services = app.packageManager.queryIntentServices(
            Intent("android.support.customtabs.trusted.TRUSTED_WEB_ACTIVITY_SERVICE").setPackage(app.packageName),
            PackageManager.GET_META_DATA
        )
        val service = services.single().serviceInfo
        assertEquals(RoundsService::class.java.name, service.name)
        assertEquals(
            R.drawable.ic_notification,
            service.metaData.getInt("android.support.customtabs.trusted.SMALL_ICON")
        )
    }
}
