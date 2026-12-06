package com.jorgelillo.core.platform

import java.util.UUID
import org.junit.rules.TestWatcher
import org.junit.runner.Description

/**
 * Gives every [JsonStore] a test opens, the app's own included, a file of its own for that test:
 * `@get:Rule val stores = JsonStoreRule()`. Lets several whole-flow tests through the real
 * `MainActivity` share a class, each starting from an empty store.
 */
class JsonStoreRule : TestWatcher() {
    override fun starting(description: Description) {
        val test = UUID.randomUUID()
        JsonStore.fileFor = { name -> "$name-$test" }
    }

    override fun finished(description: Description) {
        JsonStore.fileFor = { it }
    }
}
