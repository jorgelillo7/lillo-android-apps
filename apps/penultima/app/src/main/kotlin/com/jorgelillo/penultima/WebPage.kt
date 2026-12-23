package com.jorgelillo.penultima

import java.net.URI

/** The page this app shows, and which of its addresses a link may open. */
internal object WebPage {
    const val HOST = "penultima.jorgelillo.workers.dev"
    const val START = "https://$HOST/"

    /** A table's address: `/m/` and its 22-character token, as the page itself reads it. */
    private val TABLE = Regex("""/m/[A-Za-z0-9_-]{22}""")

    /**
     * The address to open for [link]: the table it names, without anything after its token, or the
     * start page for every other link, whoever sent it.
     */
    fun addressFor(link: String?): String {
        val uri = try {
            URI(link ?: return START)
        } catch (_: Exception) {
            return START
        }
        val ours = uri.scheme.equals("https", ignoreCase = true) &&
            uri.host.equals(HOST, ignoreCase = true) &&
            uri.port == -1 &&
            uri.userInfo == null
        val table = uri.rawPath?.takeIf { ours && TABLE.matches(it) } ?: return START
        return "https://$HOST$table"
    }
}
