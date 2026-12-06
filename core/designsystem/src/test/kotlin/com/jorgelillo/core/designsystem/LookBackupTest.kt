package com.jorgelillo.core.designsystem

import android.app.Application
import android.content.res.XmlResourceParser
import androidx.test.core.app.ApplicationProvider
import com.jorgelillo.core.platform.R as PlatformR
import kotlin.test.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/** The chosen look travels to a new phone with the app's data: both backup rule files include it. */
@RunWith(RobolectricTestRunner::class)
@Config(application = Application::class)
class LookBackupTest {
    private fun includes(xml: Int): List<Pair<String, String>> {
        val parser = ApplicationProvider.getApplicationContext<Application>().resources.getXml(xml)
        val found = mutableListOf<Pair<String, String>>()
        while (parser.next() != XmlResourceParser.END_DOCUMENT) {
            if (parser.eventType == XmlResourceParser.START_TAG && parser.name == "include") {
                found += parser.getAttributeValue(null, "domain") to parser.getAttributeValue(null, "path")
            }
        }
        return found
    }

    @Test
    fun theLookChoiceIsInEveryBackup() {
        val look = "sharedpref" to "${LilloThemeModes.FILE}.xml"
        val data = "file" to "datastore/"
        val androidTwelve = includes(PlatformR.xml.lillo_data_extraction_rules)
        val older = includes(PlatformR.xml.lillo_backup_rules)
        // Android 12+: cloud backup and device transfer each list both.
        assertTrue(androidTwelve.count { it == look } == 2 && androidTwelve.count { it == data } == 2, "$androidTwelve")
        assertTrue(look in older && data in older, "$older")
    }
}
