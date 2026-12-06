package com.jorgelillo.core.screenshottesting

import android.provider.Settings
import androidx.compose.runtime.Composable
import androidx.compose.ui.test.SemanticsNodeInteraction
import androidx.compose.ui.test.isRoot
import androidx.compose.ui.test.junit4.ComposeContentTestRule
import androidx.compose.ui.test.onLast
import androidx.compose.ui.test.onRoot
import com.github.takahirom.roborazzi.ExperimentalRoborazziApi
import com.github.takahirom.roborazzi.RoborazziATFAccessibilityCheckOptions
import com.github.takahirom.roborazzi.RoborazziATFAccessibilityChecker
import com.github.takahirom.roborazzi.RoborazziOptions
import com.github.takahirom.roborazzi.captureRoboImage
import com.github.takahirom.roborazzi.captureScreenRoboImage
import com.github.takahirom.roborazzi.checkRoboAccessibility
import com.google.android.apps.common.testing.accessibility.framework.AccessibilityCheckPreset
import com.google.android.apps.common.testing.accessibility.framework.AccessibilityViewCheckResult
import com.google.android.apps.common.testing.accessibility.framework.checks.TextContrastCheck
import com.google.android.apps.common.testing.accessibility.framework.uielement.ViewHierarchyElement
import org.hamcrest.Description
import org.hamcrest.TypeSafeMatcher
import org.robolectric.RuntimeEnvironment

/**
 * Up to 0.5% of the pixels may differ: images are recorded on a Mac and verified on Linux CI,
 * where text anti-aliasing differs a little. A real change moves far more than that.
 */
val LilloRoborazziOptions = RoborazziOptions(
    compareOptions = RoborazziOptions.CompareOptions(changeThreshold = 0.005f)
)

private val ChecksButContrast = AccessibilityCheckPreset.getAccessibilityHierarchyChecksForPreset(
    AccessibilityCheckPreset.LATEST
)
    .filterNot { it is TextContrastCheck }
    .toSet()

/** Below this height (px) a text node is a sliver at a scroll edge, not something to read. */
private const val SLIVER_PX = 24

/**
 * Not text contrast problems: disabled controls (exempt in WCAG 1.4.3, Material dims them on purpose;
 * a disabled button's text is its own enabled node, so its ancestors are checked too) and emoji,
 * which are pictures that ATF measures as if they were letters, and lines cut to a sliver by a
 * scrolling container's edge.
 */
private val NotContrastProblems = object : TypeSafeMatcher<AccessibilityViewCheckResult>() {
    override fun describeTo(description: Description) {
        description.appendText("a disabled element, an emoji or a sliver at a scroll edge")
    }

    override fun matchesSafely(item: AccessibilityViewCheckResult): Boolean {
        val text = item.element?.text?.toString().orEmpty()
        if (text.isNotBlank() && text.none { it.isLetterOrDigit() }) return true
        // A line cut to a sliver by a scrolling container's edge: nothing to read, and ATF then
        // measures it against itself. Its contrast is checked where it shows whole.
        if ((item.element?.boundsInScreen?.height ?: Int.MAX_VALUE) < SLIVER_PX) return true
        var element: ViewHierarchyElement? = item.element
        while (element != null) {
            if (!element.isEnabled) return true
            // Typed as Any: ATF's return type carries an annotation from a library not on this classpath.
            val parent: Any? = element.parentView
            element = parent as? ViewHierarchyElement
        }
        return false
    }
}

/**
 * Shows [content] and records or verifies it as `src/test/screenshots/<name>.png` (recordRoborazziDebug
 * / verifyRoborazziDebug). The clock is frozen first, so animations (confetti, countdowns) are
 * captured at their start every time: advance [ComposeContentTestRule.mainClock] in [beforeCapture]
 * to capture a later moment.
 */
fun ComposeContentTestRule.captureScreenshot(
    name: String,
    beforeCapture: ComposeContentTestRule.() -> Unit = {},
    content: @Composable () -> Unit
) {
    freeze()
    setContent(content)
    mainClock.advanceTimeByFrame()
    beforeCapture()
    onRoot().captureRoboImage("src/test/screenshots/$name.png", roborazziOptions = LilloRoborazziOptions)
    onRoot().checkAccessibility()
}

/** A screenshot's name in one of an app's two looks: the dark one as [name], the light one with `_light` added. */
fun lookName(name: String, dark: Boolean): String = if (dark) name else "${name}_light"

/**
 * [captureScreenshot] in the app's dark or light look, named by [lookName]. [theme] puts the
 * content in the app's look for `dark`, for example `{ dark, content -> LilloTheme(if (dark) D else L, content) }`.
 */
fun ComposeContentTestRule.captureLightDark(
    name: String,
    dark: Boolean,
    theme: @Composable (dark: Boolean, content: @Composable () -> Unit) -> Unit,
    beforeCapture: ComposeContentTestRule.() -> Unit = {},
    content: @Composable () -> Unit
) = captureScreenshot(lookName(name, dark), beforeCapture) { theme(dark, content) }

/**
 * Like [captureScreenshot], for a screen with a bottom sheet or a dialog open: those live in their
 * own window, out of reach of a root capture. Captures every window as the screen shows them and
 * audits the topmost one. The clock keeps running (a sheet held mid-slide never settles), so it is
 * captured once it has slid in; "Remove animations" is on as in [captureScreenshot].
 */
@OptIn(ExperimentalRoborazziApi::class)
fun ComposeContentTestRule.captureScreenWithSheet(
    name: String,
    beforeCapture: ComposeContentTestRule.() -> Unit = {},
    content: @Composable () -> Unit
) {
    removeAnimations()
    setContent(content)
    waitForIdle()
    beforeCapture()
    waitForIdle()
    captureScreenRoboImage("src/test/screenshots/$name.png", roborazziOptions = LilloRoborazziOptions)
    onAllNodes(isRoot()).onLast().checkAccessibility()
}

private fun ComposeContentTestRule.freeze() {
    mainClock.autoAdvance = false
    removeAnimations()
}

private fun removeAnimations() {
    // "Remove animations" on: entrance animations show their end state (see animationsEnabled).
    Settings.Global.putFloat(
        RuntimeEnvironment.getApplication().contentResolver,
        Settings.Global.ANIMATOR_DURATION_SCALE,
        0f
    )
}

/**
 * The same screen through Google's Accessibility Test Framework: every screenshot test is an
 * accessibility audit too (labels, touch targets, text contrast at WCAG AA…).
 */
private fun SemanticsNodeInteraction.checkAccessibility() {
    checkRoboAccessibility(
        roborazziATFAccessibilityCheckOptions = RoborazziATFAccessibilityCheckOptions(
            checker = RoborazziATFAccessibilityChecker(checks = ChecksButContrast),
            failureLevel = RoborazziATFAccessibilityChecker.CheckLevel.Warning
        )
    )
    checkRoboAccessibility(
        roborazziATFAccessibilityCheckOptions = RoborazziATFAccessibilityCheckOptions(
            checker = RoborazziATFAccessibilityChecker(
                checks = setOf(TextContrastCheck()),
                suppressions = NotContrastProblems
            ),
            failureLevel = RoborazziATFAccessibilityChecker.CheckLevel.Warning
        )
    )
}
