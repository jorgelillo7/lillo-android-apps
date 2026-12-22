package com.jorgelillo.whoslying.domain

import java.text.Normalizer
import kotlin.random.Random
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

object Rules {
    const val MIN_PLAYERS = 3
    const val MAX_PLAYERS = 24

    /** Longest player's name the app takes: it is shown big on the reveal curtain. */
    const val MAX_NAME = 20

    /** Impostors and journalists together: at most half the group (3 → 1, 4 → 2, 24 → 12). */
    fun maxInfiltrators(players: Int): Int = players / 2

    /** Discussion timer choices in seconds: off, then 1 to 24 minutes. */
    val TIMER_OPTIONS = listOf(0) + (1..24).map { it * 60 }

    /** About a minute of discussion per player. */
    fun recommendedTimer(players: Int): Int = players.coerceIn(1, 24) * 60

    /** Fewest impostors the mode allows with these settings: none in Mysterious when a journalist plays. */
    fun minImpostors(settings: GameSettings): Int =
        if (settings.mode == GameMode.MYSTERIOUS && settings.journalists > 0) 0 else 1

    /** [settings] with its impostor and journalist counts brought within what [players] allow. */
    fun fit(settings: GameSettings, players: Int): GameSettings {
        val cap = maxInfiltrators(players).coerceAtLeast(1)
        return when (settings.mode) {
            GameMode.MYSTERIOUS -> {
                val journalists = settings.journalists.coerceIn(0, cap)
                val impostors = settings.impostors.coerceIn(0, cap - journalists)
                settings.copy(
                    journalists = journalists,
                    impostors = if (impostors + journalists == 0) 1 else impostors
                )
            }

            else -> settings.copy(impostors = settings.impostors.coerceIn(1, cap), journalists = 0)
        }
    }

    fun canStart(players: Int, settings: GameSettings): Boolean {
        if (players !in MIN_PLAYERS..MAX_PLAYERS) return false
        if (settings.mode == GameMode.CHAOS) return true
        val journalists = if (settings.mode == GameMode.MYSTERIOUS) settings.journalists else 0
        return settings.impostors >= minImpostors(settings) && journalists >= 0 &&
            settings.impostors + journalists in 1..maxInfiltrators(players)
    }

    /** Lower case, no accents, no surrounding spaces: "Café " matches "cafe". */
    fun normalize(text: String): String =
        Normalizer.normalize(text.trim().lowercase(), Normalizer.Form.NFD).replace(Regex("\\p{M}+"), "")

    /**
     * Whether [guess] names [word]. Case, accents, spaces, hyphens, plain punctuation and a leading
     * article do not count. In a word of [TYPO_MIN_LETTERS] letters or more, one typo makes it
     * [GuessMatch.NEARLY]: it may be a slip ("Pizarra", "Pizara") or another word ("Playa", "Plaza"), and
     * only the group can tell. A digit is never a typo, nor is a guess that spells one of [others], the
     * words of the packs.
     */
    fun match(guess: String, word: String, others: Collection<String> = emptyList()): GuessMatch {
        val typed = bare(guess)
        val secret = bare(word)
        return when {
            // A symbol says something ("C++", "🍕"): compared as written.
            typed == null || secret == null ->
                if (normalize(guess) == normalize(word)) GuessMatch.RIGHT else GuessMatch.WRONG

            typed == secret -> GuessMatch.RIGHT

            secret.length >= TYPO_MIN_LETTERS && typed.filter(Char::isDigit) == secret.filter(Char::isDigit) &&
                isOneTypoAway(typed, secret) && others.none { bare(it) == typed } -> GuessMatch.NEARLY

            else -> GuessMatch.WRONG
        }
    }

    private const val TYPO_MIN_LETTERS = 5
    private val ARTICLES = setOf("el", "la", "los", "las", "lo", "un", "una", "unos", "unas", "the", "a", "an")

    /** What a guess may lack or add without changing the word. */
    private val SEPARATORS = Regex("[\\s\\-–—'’\"“”.,;:!?¡¿()]+")

    /** The letters and digits of [text], normalised and with no leading article; null if it holds anything else, or nothing. */
    private fun bare(text: String): String? {
        val words = normalize(text).split(SEPARATORS).filter { it.isNotEmpty() }
        val bare = (if (words.size > 1 && words.first() in ARTICLES) words.drop(1) else words).joinToString("")
        return bare.takeIf { it.isNotEmpty() && it.all(Char::isLetterOrDigit) }
    }

    /** One letter changed, missing or added, or two neighbours swapped. */
    private fun isOneTypoAway(a: String, b: String): Boolean {
        val same = a.commonPrefixWith(b).length
        fun restMatches(fromA: Int, fromB: Int) = a.drop(same + fromA) == b.drop(same + fromB)
        return restMatches(1, 1) || restMatches(1, 0) || restMatches(0, 1) ||
            (restMatches(2, 2) && a.drop(same).take(2) == b.drop(same).take(2).reversed())
    }
}

/** How close a guess is to the word: only the group can decide on [NEARLY]. */
enum class GuessMatch { RIGHT, NEARLY, WRONG }

@Serializable
sealed interface Outcome {
    @Serializable
    data object CiviliansWin : Outcome

    /** Impostors and/or journalists survived until at most one civilian was left. */
    @Serializable
    data class InfiltratorsWin(val roles: Set<Role>) : Outcome

    @Serializable
    data object JournalistGuessed : Outcome

    /** An impostor voted out in Original named the word ([GameSettings.impostorLastGuess]). */
    @Serializable
    data object ImpostorGuessed : Outcome

    /** Chaos game where everyone was an impostor: nobody wins, the fun is finding out. */
    @Serializable
    data object NoCivilians : Outcome

    /** The group ended the game before anyone won. */
    @Serializable
    data object EndedEarly : Outcome
}

/** Result of voting someone out; [mustGuess]: they get one guess at the word before the game goes on. */
@Serializable
data class Elimination(val player: String, val role: Role, @SerialName("journalistMustGuess") val mustGuess: Boolean)

/**
 * A game in progress. Immutable: every move returns the next state, so the UI (and tests) always
 * hold a consistent snapshot and Compose sees each change. Serializable so the app can bring a game
 * back after Android stops it in the background; it holds every secret, so it is never shared.
 */
@Serializable
class Game private constructor(
    val cards: List<Card>,
    val civilianWord: String,
    val category: String,
    val starter: String,
    /** Chaos games are played for fun: they never score. */
    val scored: Boolean = true,
    /** A voted-out impostor gets a last guess at the word, as journalists always do. */
    val impostorsGuess: Boolean = false,
    private val eliminated: Set<String> = emptySet(),
    val outcome: Outcome? = null,
    /** The eliminated journalist, or impostor with [impostorsGuess], who still gets a guess at the word. */
    val pendingGuess: String? = null,
    /** Who the last vote sent out, and what they were. */
    val lastElimination: Elimination? = null,
    /**
     * The similar word dealt for this game, whether or not a card shows it (another word of the pack when
     * the entry has none); null only when the pack has no other word.
     */
    val similarWord: String? = null
) {
    val alive: List<Card> get() = cards.filter { it.player !in eliminated }
    val isOver: Boolean get() = outcome != null

    fun cardOf(player: String): Card = cards.first { it.player == player }

    fun eliminate(player: String): Game {
        check(!isOver && pendingGuess == null) { "Game is not waiting for a vote" }
        val card = cardOf(player)
        val mustGuess = card.role == Role.JOURNALIST || (card.role == Role.IMPOSTOR && impostorsGuess)
        val next = copy(eliminated = eliminated + player, lastElimination = Elimination(player, card.role, mustGuess))
        return if (mustGuess) next.copy(pendingGuess = player) else next.copy(outcome = next.evaluate())
    }

    /** How close [text] is to the word ([Rules.match]); [packWords] are the words it could be confused with. */
    fun match(text: String, packWords: Collection<String> = emptyList()): GuessMatch =
        Rules.match(text, civilianWord, packWords + listOfNotNull(similarWord))

    /** The eliminated player's last chance at the word. */
    fun guess(text: String): Game = settleGuess(match(text) == GuessMatch.RIGHT)

    /** The last chance decided: by the app when it recognises the word, by the group when it does not. */
    fun settleGuess(right: Boolean): Game {
        val guesser = checkNotNull(pendingGuess) { "Nobody is guessing" }
        val won = if (cardOf(guesser).role == Role.IMPOSTOR) Outcome.ImpostorGuessed else Outcome.JournalistGuessed
        return copy(pendingGuess = null, outcome = if (right) won else evaluate())
    }

    /** The game ended on a right guess at the word, by a journalist or an impostor. */
    val wordGuessed: Boolean get() = outcome == Outcome.JournalistGuessed || outcome == Outcome.ImpostorGuessed

    /** Ends the game now and shows who was who. */
    fun reveal(): Game {
        if (outcome != null) return this
        val end = when {
            cards.none { it.role == Role.CIVILIAN } -> Outcome.NoCivilians
            else -> evaluate() ?: Outcome.EndedEarly
        }
        return copy(pendingGuess = null, outcome = end)
    }

    private fun copy(
        eliminated: Set<String> = this.eliminated,
        outcome: Outcome? = this.outcome,
        pendingGuess: String? = this.pendingGuess,
        lastElimination: Elimination? = this.lastElimination
    ) = Game(
        cards,
        civilianWord,
        category,
        starter,
        scored,
        impostorsGuess,
        eliminated,
        outcome,
        pendingGuess,
        lastElimination,
        similarWord
    )

    private fun evaluate(): Outcome? {
        val civilians = alive.count { it.role == Role.CIVILIAN }
        val infiltrators = alive.filter { it.role != Role.CIVILIAN }.map { it.role }.toSet()
        // Everyone an impostor (chaos): it ends when the votes leave one player, or on reveal.
        if (cards.none { it.role == Role.CIVILIAN }) return if (alive.size <= 1) Outcome.NoCivilians else null
        return when {
            infiltrators.isEmpty() -> Outcome.CiviliansWin
            civilians <= 1 -> Outcome.InfiltratorsWin(infiltrators)
            else -> null
        }
    }

    companion object {
        /** Chance that a chaos game is all in: everyone an impostor, nobody with a hint. */
        const val ALL_IN_PROBABILITY = 1.0 / 5

        /** Chance that a chaos game goes past the cap without being all in. */
        const val PAST_CAP_PROBABILITY = 1.0 / 5

        fun deal(players: List<String>, settings: GameSettings, pack: WordPack, entry: Entry, random: Random): Game {
            require(Rules.canStart(players.size, settings)) { "Invalid setup" }
            val roll = if (settings.mode == GameMode.CHAOS) random.nextDouble() else 1.0
            val allIn = roll < ALL_IN_PROBABILITY
            val chaosStrikes = roll < ALL_IN_PROBABILITY + PAST_CAP_PROBABILITY
            val cap = Rules.maxInfiltrators(players.size)
            val impostors = when {
                allIn -> players.size
                chaosStrikes -> random.nextInt(cap + 1, players.size)
                settings.mode == GameMode.CHAOS -> random.nextInt(1, cap + 1)
                else -> settings.impostors
            }
            val journalists = if (settings.mode == GameMode.MYSTERIOUS) settings.journalists else 0
            val shuffled = players.indices.shuffled(random)
            val impostorIdx = shuffled.take(impostors).toSet()
            val journalistIdx = shuffled.drop(impostors).take(journalists).toSet()
            val decoy =
                entry.decoys.randomOrNull(random)
                    ?: pack.entries.map { it.word }.filter { it != entry.word }.randomOrNull(random)

            val cards = players.mapIndexed { i, name ->
                val role = when (i) {
                    in impostorIdx -> Role.IMPOSTOR
                    in journalistIdx -> Role.JOURNALIST
                    else -> Role.CIVILIAN
                }
                when {
                    role == Role.CIVILIAN -> Card(
                        name,
                        role,
                        entry.word,
                        hint = null,
                        knowsRole =
                            settings.mode != GameMode.MYSTERIOUS
                    )

                    role == Role.JOURNALIST -> Card(name, role, word = null, hint = null, knowsRole = true)

                    // Drawing the similar word would give a Mysterious impostor away: they draw blind, and know it.
                    settings.mode == GameMode.MYSTERIOUS ->
                        if (settings.drawing) {
                            Card(name, role, word = null, hint = null, knowsRole = true)
                        } else {
                            Card(name, role, decoy, hint = null, knowsRole = false)
                        }

                    else -> {
                        val withHint = when {
                            allIn -> false
                            chaosStrikes -> random.nextBoolean()
                            settings.mode == GameMode.CHAOS -> true
                            else -> settings.impostorHint
                        }
                        Card(name, role, word = null, hint = decoy.takeIf { withHint }, knowsRole = true)
                    }
                }
            }
            val starter = cards.filter { it.role != Role.JOURNALIST }.random(random).player
            return Game(
                cards,
                entry.word,
                pack.name,
                starter,
                scored = settings.mode != GameMode.CHAOS,
                impostorsGuess = settings.mode == GameMode.ORIGINAL && settings.impostorLastGuess,
                similarWord = decoy
            )
        }
    }
}

/**
 * Picks the next secret word. A word doesn't come back until about 90% of the chosen packs have
 * been played; after that, the ones played longest ago come first.
 */
object WordPicker {
    /** Played words remembered across games, newest first. */
    const val RECENT_MEMORY = 3000

    /** Share of the pool kept available once almost everything was played. */
    private const val FRESH_SHARE = 10

    fun pick(packs: List<WordPack>, recent: List<String>, random: Random): Pair<WordPack, Entry> {
        val all = packs.flatMap { pack -> pack.entries.map { pack to it } }
        require(all.isNotEmpty()) { "No words" }
        val avoid = avoided(all.map { it.second.word }, recent)
        return all.filterNot { (_, entry) -> entry.word in avoid }.ifEmpty { all }.random(random)
    }

    /** How many words of [packs] haven't been played yet, out of how many. */
    fun unplayed(packs: List<WordPack>, recent: List<String>): Pair<Int, Int> {
        val words = packs.flatMap { pack -> pack.entries.map { it.word } }.toSet()
        return (words - recent.toSet()).size to words.size
    }

    private fun avoided(pool: List<String>, recent: List<String>): Set<String> {
        val inPool = pool.toSet()
        val window = inPool.size - (inPool.size / FRESH_SHARE).coerceAtLeast(1)
        return recent.filter { it in inPool }.distinct().take(window).toSet()
    }
}
