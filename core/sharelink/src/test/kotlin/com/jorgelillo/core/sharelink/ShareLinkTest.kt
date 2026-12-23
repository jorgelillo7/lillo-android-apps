package com.jorgelillo.core.sharelink

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.serialization.Serializable

class ShareLinkTest {

    @Serializable
    data class Thing(val name: String, val items: List<String> = emptyList())

    private val links = ShareLink(Thing.serializer(), "/x/")
    private val thing = Thing("Árbol de Navidad 🎄", List(40) { "palabra $it" })

    @Test
    fun roundTripsThroughEveryForm() {
        val code = links.encode(thing)
        assertEquals(thing, links.decode(code))
        assertEquals(thing, links.fromText(links.link(thing)))
        assertEquals(thing, links.fromText("¡Mira esto! ${links.link(thing)} 😄"))
        assertEquals(thing, links.fromText(code))
        val website = "https://jorgelillo7.github.io/x/?d=" + java.net.URLEncoder.encode(code, "UTF-8")
        assertEquals(thing, links.fromText(website))
    }

    @Test
    fun compressesRepetitiveContent() {
        assertTrue(links.link(thing).length < 300, "${links.link(thing).length}")
    }

    @Test
    fun garbageAndOtherPagesAreNull() {
        assertNull(links.fromText(""))
        assertNull(links.fromText("1notbase64!!"))
        assertNull(links.decode(links.encode(thing).dropLast(10)))
        assertNull(links.fromText("https://example.com/"))
        assertNull(links.fromText("https://jorgelillo7.github.io/x/?d=%zz"))
        assertNull(links.fromText("https://jorgelillo7.github.io/x/?d=1abc%"))
        assertNull(ShareLink(Thing.serializer(), "/y/").codeFromLink(links.link(thing)))
    }

    @Test
    fun aCodeLongerThanTheLimitIsRefusedUnread() {
        val long = Thing("x", List(5_000) { "palabra única ${it * 7919} ${it * 104729}" })
        val code = links.encode(long)
        assertTrue(code.length > ShareLink.MAX_CODE_CHARS, "${code.length}")
        assertNull(links.decode(code))
    }

    @Test
    fun aCodeThatInflatesPastTheLimitIsRefused() {
        // A few kilobytes that expand to megabytes: the shape of a decompression bomb.
        val bomb = Thing("x", listOf("a".repeat(4 * 1024 * 1024)))
        val code = links.encode(bomb)
        assertTrue(code.length < ShareLink.MAX_CODE_CHARS, "${code.length}")
        assertNull(links.decode(code))
    }

    /** What the app's own check refuses reads as nothing in every form, and is not offered to send. */
    @Test
    fun theAppsCheckDecidesWhatALinkMayHold() {
        val checked = ShareLink(Thing.serializer(), "/x/") { thing ->
            thing.copy(name = thing.name.trim()).takeIf { it.name.isNotEmpty() }
        }
        val blank = Thing("  ")
        assertNull(checked.decode(checked.encode(blank)))
        assertNull(checked.fromText(checked.link(blank)))
        assertNull(checked.sendableLink(blank))
        assertEquals(Thing("a"), checked.fromText(checked.link(Thing(" a "))), "and it may tidy it")
        assertEquals(checked.link(thing), checked.sendableLink(thing))
        val long = Thing("x", List(5_000) { "palabra única ${it * 7919} ${it * 104729}" })
        assertNull(links.sendableLink(long), "too long to be read")
    }

    @Test
    fun aLinkJustUnderTheLimitsStillReads() {
        val big = Thing("x", List(2_000) { "palabra $it" })
        assertEquals(big, links.decode(links.encode(big)))
    }
}
