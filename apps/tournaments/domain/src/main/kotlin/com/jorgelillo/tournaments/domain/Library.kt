package com.jorgelillo.tournaments.domain

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

/** Everything the app keeps on the phone. */
@Serializable
data class Library(@SerialName("tournaments") val tournaments: List<Tournament> = emptyList()) {
    fun tournament(id: String): Tournament? = tournaments.firstOrNull { it.id == id }

    fun save(t: Tournament): Library = copy(
        tournaments = if (tournament(t.id) ==
            null
        ) {
            tournaments + t
        } else {
            tournaments.map { if (it.id == t.id) t else it }
        }
    )

    fun delete(id: String): Library = copy(tournaments = tournaments.filterNot { it.id == id })

    enum class ImportResult { ADDED, UPDATED, ALREADY_UP_TO_DATE, NEWER_HERE }

    /** A tournament from a link: new ones are added, a newer copy of one we have replaces it. */
    fun import(t: Tournament): Pair<Library, ImportResult> {
        val existing = tournament(t.id) ?: return save(t) to ImportResult.ADDED
        return when {
            t.revision > existing.revision -> save(t) to ImportResult.UPDATED
            t == existing -> this to ImportResult.ALREADY_UP_TO_DATE
            else -> this to ImportResult.NEWER_HERE
        }
    }

    /**
     * The copy on this phone that importing [t] would replace, or null when importing it replaces
     * nothing (a new tournament, the same copy, or an older one). Revisions count changes on each
     * phone separately, so a "newer" link can still lack results entered only here, and two phones
     * that each made one change reach the same revision with different results: the app asks first.
     */
    fun replacedBy(t: Tournament): Tournament? =
        tournament(t.id)?.takeIf { t.revision > it.revision || (t.revision == it.revision && t != it) }

    /** [t] in place of the copy here, once the user said so. */
    fun replace(t: Tournament): Pair<Library, ImportResult> =
        save(t) to if (tournament(t.id) == null) ImportResult.ADDED else ImportResult.UPDATED

    /** In progress first, then the most recent. */
    val sorted: List<Tournament>
        get() = tournaments.map { it to it.isOver } // once each: a Swiss champion is a whole table
            .sortedWith(
                compareBy<Pair<Tournament, Boolean>> { (_, over) -> over }
                    .thenByDescending { (t, _) -> t.epochDay }
                    .thenByDescending { (t, _) -> t.revision }
            )
            .map { (t, _) -> t }

    /** Names used before, most frequent first: offered as chips when creating a tournament. */
    val knownNames: List<String>
        get() = tournaments.flatMap { t -> t.players.map { it.name } }
            .groupBy { Stats.key(it) }.values
            .sortedByDescending { it.size }
            .map { it.last() }

    val knownGames: List<String>
        get() = tournaments.map { it.game }.filter { it.isNotBlank() }.groupBy { it.lowercase() }.values
            .sortedByDescending { it.size }.map { it.last() }
}
