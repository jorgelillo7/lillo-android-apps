package com.jorgelillo.core.designsystem

import androidx.annotation.DrawableRes
import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.unit.Dp

/**
 * One of the app's drawn illustrations (tools/art/), fitted into a [size] square. Decorative: the
 * text beside it carries the meaning, so screen readers skip it.
 */
@Composable
fun LilloIllustration(@DrawableRes id: Int, size: Dp, modifier: Modifier = Modifier) {
    Image(
        painterResource(id),
        contentDescription = null,
        contentScale = ContentScale.Fit,
        modifier = modifier.size(size)
    )
}
