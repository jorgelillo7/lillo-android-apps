package com.jorgelillo.stadiumevents.domain

import java.net.URI
import java.time.LocalDate
import kotlinx.serialization.KSerializer
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.descriptors.PrimitiveKind
import kotlinx.serialization.descriptors.PrimitiveSerialDescriptor
import kotlinx.serialization.encoding.Decoder
import kotlinx.serialization.encoding.Encoder
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonElement

/**
 * The events file published daily at [FEED_URL] (built from the stadium's agenda and Atlético de
 * Madrid's fixtures by jorgelillo7.github.io's scripts/stadium_events.py). Unknown fields are ignored
 * and unknown values fall back to the defaults, so the file can grow without breaking old apps.
 * The file is downloaded, so it is untrusted: [parse] refuses one over [MAX_CHARS] or with a
 * `version` past [SUPPORTED_VERSION], leaves out an event that does not read, and cuts every list and text to a size the screen, the widget
 * and the evening notification can show.
 */
@Serializable
data class EventFeed(val version: Int = 1, val events: List<StadiumEvent> = emptyList()) {
    companion object {
        const val FEED_URL = "https://jorgelillo7.github.io/stadium/events.json"

        private val json = Json {
            ignoreUnknownKeys = true
            coerceInputValues = true
        }

        /** The newest `version` of the file this app reads; a newer one may have renamed what it relies on. */
        const val SUPPORTED_VERSION = 1

        /** The real file is a few KB; anything this large is not ours. */
        const val MAX_CHARS = 256 * 1024
        const val MAX_EVENTS = 200
        const val MAX_DAYS = 31
        const val MAX_ID = 80
        const val MAX_TITLE = 120
        const val MAX_COMPETITION = 60
        const val MAX_TIME = 5
        const val MAX_URL = 300

        fun parse(text: String): EventFeed {
            require(text.length <= MAX_CHARS) { "feed too large: ${text.length} chars" }
            val file = json.decodeFromString(FeedFile.serializer(), text)
            require(file.version <= SUPPORTED_VERSION) { "feed version ${file.version} is newer than this app reads" }
            val events = file.events.mapNotNull { event ->
                try {
                    json.decodeFromJsonElement(StadiumEvent.serializer(), event)
                } catch (_: IllegalArgumentException) {
                    null
                }
            }
            // Every one unreadable is a broken file, not an empty calendar: the last good copy stays.
            require(events.isNotEmpty() || file.events.isEmpty()) { "no event in the feed reads" }
            return EventFeed(file.version, events).bounded()
        }

        private fun EventFeed.bounded() = copy(
            events = events.take(MAX_EVENTS).map { e ->
                e.copy(
                    id = e.id.take(MAX_ID),
                    title = e.title.take(MAX_TITLE),
                    days = e.days.take(MAX_DAYS).map { it.take(10) },
                    time = e.time?.take(MAX_TIME),
                    competition = e.competition?.take(MAX_COMPETITION),
                    url = e.url?.take(MAX_URL)
                )
            }
        )
    }
}

/** The downloaded file, each event still unread, so one bad row does not take the others with it. */
@Serializable
private data class FeedFile(val version: Int = 1, val events: List<JsonElement> = emptyList())

@Serializable
data class StadiumEvent(
    val id: String,
    val title: String,
    val kind: Kind = Kind.OTHER,
    val level: Level = Level.BUSY,
    /** ISO dates. With [either], the event is on one of them (LaLiga hasn't fixed it yet); else on all. */
    val days: List<String>,
    val either: Boolean = false,
    /** Kick-off or start, "21:00"; null when the sources don't give one. */
    val time: String? = null,
    val competition: String? = null,
    val url: String? = null
) {
    /**
     * The event's page on the stadium's or the club's site, or null when [url] is anything else: it
     * comes from a download, and a tap must open nothing but those two.
     */
    val officialPage: String?
        get() = url?.takeIf { text ->
            val uri = runCatching { URI(text) }.getOrNull()
            uri?.scheme == "https" && uri.userInfo == null && uri.host?.removePrefix("www.") in OFFICIAL_SITES
        }

    val dates: List<LocalDate> get() = days.mapNotNull { runCatching { LocalDate.parse(it) }.getOrNull() }.sorted()
}

private val OFFICIAL_SITES = setOf("riyadhairmetropolitano.com", "atleticodemadrid.com")

@Serializable
enum class Kind {
    @SerialName("match")
    MATCH,

    @SerialName("final")
    FINAL,

    @SerialName("concert")
    CONCERT,

    @SerialName("other")
    OTHER
}

@Serializable
enum class Level {
    /** A match or another big event: more traffic and people around the stadium. */
    @SerialName("busy")
    BUSY,

    /**
     * The biggest days: concerts, finals, Champions League nights, Real Madrid or Barcelona visiting,
     * and matches the home club does not play.
     */
    @SerialName("max")
    MAX
}

/** What the app keeps on the phone: the last feed it downloaded and when. */
@Serializable
data class AppState(
    val feed: EventFeed = EventFeed(),
    /** Epoch millis of the last successful download; null before the first one. */
    val fetchedAt: Long? = null,
    /** The notifications permission was asked once at first launch: never ask again. */
    val notificationsAsked: Boolean = false,
    /** The busy day the last reminder was shown for: the morning stays silent if the evening spoke. */
    @Serializable(with = IsoDateSerializer::class)
    val remindedFor: LocalDate? = null
)

/** A date stored as "2026-11-25". */
object IsoDateSerializer : KSerializer<LocalDate> {
    override val descriptor = PrimitiveSerialDescriptor("IsoDate", PrimitiveKind.STRING)

    override fun serialize(encoder: Encoder, value: LocalDate) = encoder.encodeString(value.toString())

    override fun deserialize(decoder: Decoder): LocalDate = LocalDate.parse(decoder.decodeString())
}
