package com.jorgelillo.core.designsystem

import android.app.Application
import android.app.LocaleManager
import android.provider.Settings
import android.view.View
import androidx.activity.OnBackPressedDispatcher
import androidx.activity.compose.LocalOnBackPressedDispatcherOwner
import androidx.compose.foundation.ScrollState
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.painter.ColorPainter
import androidx.compose.ui.platform.LocalUriHandler
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.platform.UriHandler
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.test.assertHeightIsAtLeast
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertIsEnabled
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollTo
import androidx.compose.ui.test.performSemanticsAction
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.unit.dp
import androidx.test.core.app.ApplicationProvider
import com.jorgelillo.core.screenshottesting.FoldTester
import com.jorgelillo.core.screenshottesting.FoldableSizes
import com.jorgelillo.core.screenshottesting.tapTag
import kotlin.test.assertFailsWith
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.shadows.ShadowToast

/** Motion, confetti, the About sheet and the language dialog, beyond what the catalogue shows. */
@RunWith(RobolectricTestRunner::class)
@Config(application = Application::class)
class BehaviourTest {
    @get:Rule
    val compose = createComposeRule()

    private val context: Application = ApplicationProvider.getApplicationContext()

    private fun removeAnimations(on: Boolean) {
        Settings.Global.putFloat(context.contentResolver, Settings.Global.ANIMATOR_DURATION_SCALE, if (on) 0f else 1f)
    }

    @Test
    fun animationsFollowThePhonesSetting() {
        var enabled: Boolean? = null
        removeAnimations(on = true)
        compose.setContent { enabled = animationsEnabled() }
        compose.waitForIdle()
        assertEquals(false, enabled)
    }

    @Test
    fun animationsAreOnByDefault() {
        var enabled: Boolean? = null
        removeAnimations(on = false)
        compose.setContent { enabled = animationsEnabled() }
        compose.waitForIdle()
        assertEquals(true, enabled)
    }

    // The clock stands still: otherwise the test waits the rain out and finds nothing left.
    private fun confetti() = compose.apply { mainClock.autoAdvance = false }.setContent {
        Box {
            ConfettiBurst("win", listOf(Color.Red), Modifier.testTag("burst"))
            ConfettiRain(listOf(Color.Red), Modifier.testTag("rain"))
        }
    }

    @Test
    fun noConfettiWithAnimationsRemoved() {
        removeAnimations(on = true)
        confetti()
        compose.onNodeWithTag("burst").assertDoesNotExist()
        compose.onNodeWithTag("rain").assertDoesNotExist()
    }

    @Test
    fun confettiWithAnimationsOn() {
        removeAnimations(on = false)
        confetti()
        compose.onNodeWithTag("burst").assertExists()
        compose.onNodeWithTag("rain").assertExists()
    }

    /** A landscape phone: short, so the actions go beside the content and a title-less page drops its header. */
    @Test
    @Config(qualifiers = "w891dp-h411dp-land")
    fun aShortPageWithoutHeaderKeepsItsActionsInTheSideColumn() {
        compose.setContent {
            LilloPage(
                title = null,
                onBack = null,
                sideActionsWhenShort = true,
                actions = { Text("About", Modifier.testTag("about")) },
                bottom = { Text("Play", Modifier.testTag("play")) }
            ) { Text("Content") }
        }
        compose.onNodeWithTag("about").assertIsDisplayed()
        compose.onNodeWithTag("play").assertIsDisplayed()
    }

    private val opened = mutableListOf<String>()
    private var noAppForLinks = false

    private fun about(playStoreUrl: String?, extra: (@Composable () -> Unit)? = null) = compose.setContent {
        MaterialTheme(lightColorScheme()) {
            CompositionLocalProvider(
                LocalUriHandler provides object : UriHandler {
                    override fun openUri(uri: String) {
                        if (noAppForLinks) throw IllegalArgumentException("Can't open $uri.")
                        opened += uri
                    }
                },
                LocalLilloThemeMode provides remember { mutableStateOf(LilloThemeMode.System) }
            ) {
                LilloAboutSheet(
                    icon = ColorPainter(Color.Red),
                    iconBackground = Color.White,
                    containerColor = Color.White,
                    texts = AboutTexts("App", versionName = "1.2", body = "Body"),
                    privacyUrl = "https://example.org/privacy",
                    playStoreUrl = playStoreUrl,
                    onDismiss = {},
                    extra = extra
                )
            }
        }
    }

    @Test
    fun theAboutSheetOpensThePrivacyPolicyAndRatesOnlyOncePublished() {
        about(playStoreUrl = null)
        compose.onNodeWithTag("rate").assertDoesNotExist()
        compose.onNodeWithTag("language").assertExists()
        compose.onNodeWithTag("privacy").performClick()
        assertEquals(listOf("https://example.org/privacy"), opened)
    }

    @Test
    fun theAboutSheetLabelsItsVersionRateAndPrivacyWithCoresTexts() {
        about(playStoreUrl = "https://play.google.com/store/apps/details?id=x")
        compose.onNodeWithText("Version 1.2").assertExists()
        compose.onNodeWithTag("rate").assertTextEquals("Rate on Google Play")
        compose.onNodeWithTag("privacy").assertTextEquals("Privacy policy")
    }

    @Test
    fun aLinkNoAppCanOpenSaysSoInsteadOfCrashing() {
        noAppForLinks = true
        about(playStoreUrl = null)
        compose.onNodeWithTag("privacy").performClick()
        assertEquals("No app on this phone can open the link", ShadowToast.getTextOfLatestToast())
    }

    /** What [aLinkNoAppCanOpenSaysSoInsteadOfCrashing] stands in for: Compose's own handler throws this. */
    @Test
    fun composesLinkHandlerThrowsWhenNoAppCanOpenALink() {
        shadowOf(ApplicationProvider.getApplicationContext<Application>()).checkActivities(true)
        lateinit var handler: UriHandler
        compose.setContent { handler = LocalUriHandler.current }
        compose.runOnIdle {
            assertFailsWith<IllegalArgumentException> { handler.openUri("https://example.org/privacy") }
        }
    }

    @Test
    fun aPublishedAppOffersToRateIt() {
        about(playStoreUrl = "https://play.google.com/store/apps/details?id=x")
        compose.onNodeWithTag("rate").performClick()
        assertEquals(listOf("https://play.google.com/store/apps/details?id=x"), opened)
    }

    /**
     * A landscape phone, with an app's extra block (a widget card) under the text: the sheet opens
     * expanded and scrolls, so the look, the language, rating and privacy can all be reached.
     */
    @Test
    @Config(qualifiers = "w891dp-h411dp-land")
    fun everyAboutRowIsReachableOnAShortScreen() {
        about(playStoreUrl = "https://play.google.com/store/apps/details?id=x") {
            Box(Modifier.fillMaxWidth().height(240.dp).testTag("extra"))
        }
        listOf("theme_dark", "language", "rate", "privacy").forEach { tag ->
            compose.onNodeWithTag(tag).performScrollTo().assertIsDisplayed()
        }
        compose.onNodeWithTag("theme_dark").assertHeightIsAtLeast(40.dp)
        compose.onNodeWithTag("privacy").performClick()
        assertEquals(listOf("https://example.org/privacy"), opened)
    }

    @Test
    fun thePasteLinkDialogImportsWhatWasPastedOnceThereIsSomething() {
        val imported = mutableListOf<String>()
        compose.setContent {
            LilloPasteLinkDialog("Import a pack", "https://…", onImport = {
                imported += it
            }, onDismiss = {}, tagPrefix = "pack")
        }
        compose.onNodeWithTag("pack_ok").assertIsNotEnabled()
        compose.onNodeWithTag("pack_text").performTextInput("Look: https://jorgelillo7.github.io/p/#abc")
        compose.onNodeWithTag("pack_ok").assertIsEnabled().performClick()
        assertEquals(listOf("Look: https://jorgelillo7.github.io/p/#abc"), imported)
    }

    @Test
    fun tapTagTapsATaggedNodeAndOtherwiseSaysWhatWasOnScreen() {
        var taps = 0
        compose.setContent { Text("Play", Modifier.testTag("play").clickable { taps++ }) }
        compose.tapTag("play", timeoutMillis = 1_000)
        assertEquals(1, taps)
        val failure = assertThrows(AssertionError::class.java) { compose.tapTag("missing", timeoutMillis = 100) }
        assertTrue(
            failure.message,
            failure.message!!.contains("'missing' never showed up") && failure.message!!.contains("Play")
        )
    }

    @Test
    fun theLanguageDialogSetsTheAppsLanguageOrGoesBackToThePhones() {
        val locales = context.getSystemService(LocaleManager::class.java)
        var open by mutableStateOf(true)
        compose.setContent { if (open) LilloLanguageDialog(onDismiss = { open = false }) }
        compose.onNodeWithTag("language_es").performClick()
        assertEquals("es", locales.applicationLocales.toLanguageTags())
        assertEquals(false, open)

        open = true
        compose.onNodeWithTag("language_system").performClick()
        assertEquals("", locales.applicationLocales.toLanguageTags())
    }

    @Test
    fun leavingWithSomethingToLoseAsksFirst() {
        lateinit var back: OnBackPressedDispatcher
        var dirty by mutableStateOf(true)
        val left = mutableListOf<String>()
        compose.setContent {
            back = LocalOnBackPressedDispatcherOwner.current!!.onBackPressedDispatcher
            MaterialTheme(lightColorScheme()) {
                val guard = rememberLeaveGuard(ask = dirty, onBack = { left += "back" })
                Text("Close", Modifier.testTag("close").clickable { guard { left += "close" } })
            }
        }
        compose.runOnIdle { back.onBackPressed() }
        compose.onNodeWithTag("discard_cancel").performClick()
        compose.onNodeWithTag("discard").assertDoesNotExist()
        assertEquals(emptyList<String>(), left)

        compose.runOnIdle { back.onBackPressed() }
        compose.onNodeWithTag("discard").performClick()
        compose.onNodeWithTag("close").performClick()
        compose.onNodeWithTag("discard").performClick()
        assertEquals(listOf("back", "close"), left)

        dirty = false
        compose.onNodeWithTag("close").performClick()
        compose.onNodeWithTag("discard").assertDoesNotExist()
        assertEquals(listOf("back", "close", "close"), left)
    }

    @Test
    fun aDoubleTapOnDiscardLeavesOnce() {
        var left = 0
        compose.setContent {
            MaterialTheme(lightColorScheme()) {
                val guard = rememberLeaveGuard(ask = true, onBack = {})
                Text("Close", Modifier.testTag("close").clickable { guard { left++ } })
            }
        }
        compose.onNodeWithTag("close").performClick()
        compose.waitForIdle()
        compose.mainClock.autoAdvance = false
        repeat(2) { compose.onNodeWithTag("discard").performSemanticsAction(SemanticsActions.OnClick) }
        compose.mainClock.autoAdvance = true
        compose.waitForIdle()
        assertEquals(1, left)
    }

    /** Side column, bottom bar, readable width: a page's layouts share the place of its content. */
    @Test
    fun aPageKeepsItsScrollWhenThePhoneIsFoldedOrTurned() {
        val fold = FoldTester(compose)
        lateinit var scroll: ScrollState
        fold.setContent {
            MaterialTheme(lightColorScheme()) {
                LilloPage(title = null, onBack = {}, sideActionsWhenShort = true, readable = true) {
                    scroll = rememberScrollState()
                    Column(Modifier.weight(1f).verticalScroll(scroll)) { repeat(100) { Text("Line $it") } }
                }
            }
        }
        compose.runOnIdle { runBlocking { scroll.scrollTo(300) } }
        listOf(FoldableSizes.OuterSideways, FoldableSizes.InnerSquare, FoldableSizes.Outer).forEach { size ->
            fold.to(size)
            compose.runOnIdle { assertEquals(size.toString(), 300, scroll.value) }
        }
    }

    @Test
    fun theScreenStaysOnOnlyWhileAsked() {
        lateinit var view: View
        var playing by mutableStateOf(true)
        compose.setContent {
            view = LocalView.current
            KeepScreenOn(playing)
        }
        compose.runOnIdle { assertTrue(view.keepScreenOn) }
        playing = false
        compose.runOnIdle { assertFalse(view.keepScreenOn) }
    }
}
