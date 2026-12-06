package com.jorgelillo.slipper

import android.app.Application
import com.jorgelillo.slipper.data.savedStore
import java.time.LocalDate

/** App-wide singletons (manual DI: the app is small enough not to need Hilt). */
open class SlipperApplication : Application() {
    val store by lazy { savedStore(this) }

    /** Today, as epoch day; tests override it to move the clock. */
    open fun today(): Long = LocalDate.now().toEpochDay()
}
