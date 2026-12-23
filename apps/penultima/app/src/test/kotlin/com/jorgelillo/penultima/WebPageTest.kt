package com.jorgelillo.penultima

import kotlin.test.Test
import kotlin.test.assertEquals

class WebPageTest {
    private val table = "https://penultima.jorgelillo.workers.dev/m/aB3_dE6-hI9kL2nO5qR8tU"

    @Test
    fun `a table's link opens that table`() {
        assertEquals(table, WebPage.addressFor(table))
        assertEquals(table, WebPage.addressFor("HTTPS://Penultima.Jorgelillo.Workers.Dev/m/aB3_dE6-hI9kL2nO5qR8tU"))
    }

    @Test
    fun `what follows a table's token is left out`() {
        assertEquals(table, WebPage.addressFor("$table?utm_source=whatsapp"))
        assertEquals(table, WebPage.addressFor("$table#bill"))
    }

    @Test
    fun `no link and the start page's own link open the start page`() {
        assertEquals(WebPage.START, WebPage.addressFor(null))
        assertEquals(WebPage.START, WebPage.addressFor("https://penultima.jorgelillo.workers.dev/"))
        assertEquals(WebPage.START, WebPage.addressFor("https://penultima.jorgelillo.workers.dev"))
    }

    @Test
    fun `any other address of the site opens the start page`() {
        for (path in listOf(
            "/api/m/aB3_dE6-hI9kL2nO5qR8tU",
            "/m/",
            "/m/short",
            "/m/aB3_dE6-hI9kL2nO5qR8tU/x",
            "/sw.js"
        )) {
            assertEquals(WebPage.START, WebPage.addressFor("https://penultima.jorgelillo.workers.dev$path"), path)
        }
        assertEquals(
            WebPage.START,
            WebPage.addressFor("https://penultima.jorgelillo.workers.dev/m/aB3_dE6-hI9kL2nO5qR8t%55")
        )
    }

    @Test
    fun `a link to anywhere else opens the start page`() {
        val elsewhere = listOf(
            "https://example.com/m/aB3_dE6-hI9kL2nO5qR8tU",
            "http://penultima.jorgelillo.workers.dev/m/aB3_dE6-hI9kL2nO5qR8tU",
            "https://penultima.jorgelillo.workers.dev:8443/m/aB3_dE6-hI9kL2nO5qR8tU",
            "https://penultima.jorgelillo.workers.dev@example.com/m/aB3_dE6-hI9kL2nO5qR8tU",
            "https://user@penultima.jorgelillo.workers.dev/m/aB3_dE6-hI9kL2nO5qR8tU",
            "https://penultima.jorgelillo.workers.dev.example.com/m/aB3_dE6-hI9kL2nO5qR8tU",
            "javascript:alert(1)",
            "content://com.example/file",
            "not a link at all",
            ""
        )
        for (link in elsewhere) assertEquals(WebPage.START, WebPage.addressFor(link), link)
    }
}
