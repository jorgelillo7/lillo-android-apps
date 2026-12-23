package com.jorgelillo.tournaments.domain

import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ShareTest {

    private val names = listOf(
        "Pepe", "Luis", "María José", "Ana", "Íñigo", "Zoë", "Carlos", "Lucía",
        "Javi", "Marta", "Sergio", "Paula", "Álvaro", "Nuria", "Diego", "Sara"
    )

    private fun played(): Tournament {
        var t = Tournaments.create(
            "abc123",
            "Viernes de Magic",
            20_371,
            names,
            Format.ELIMINATION,
            game = "Magic",
            random = Random(4)
        )
        while (Tournaments.pending(t).isNotEmpty()) {
            t = Tournaments.record(t, Tournaments.pending(t).first(), 2, 1, "20 vidas a 0, mazo rojo")
        }
        return t
    }

    @Test
    fun roundTrip() {
        val t = played()
        assertEquals(t, Share.decode(Share.encode(t)))
    }

    /** A link is offered only when this app reads it back; one the other phone would refuse gets none. */
    @Test
    fun onlyATournamentTheOtherPhoneAcceptsCanBeSent() {
        val t = played()
        assertEquals(t, Share.fromText(Share.sendableLink(t)!!))
        val tooLong = t.copy(matches = t.matches.map { it.copy(comment = "x".repeat(Share.MAX_COMMENT + 1)) })
        assertEquals(null, Share.sendableLink(tooLong))
    }

    @Test
    fun smallEnoughForAQrCode() {
        val link = Share.link(played())
        // A QR code (level M) holds ~2,300 characters; stay well below to keep it easy to scan.
        assertTrue(link.length < 1_000, "link is ${link.length} chars")
    }

    @Test
    fun sixtyFourPlayersStillFitAQrCode() {
        var t = Tournaments.create(
            "abc123",
            "Liga de verano",
            20_371,
            (1..64).map {
                "Jugador número $it"
            },
            Format.ELIMINATION,
            random = Random(1)
        )
        while (Tournaments.pending(t).isNotEmpty()) {
            t = Tournaments.record(t, Tournaments.pending(t).first(), 2, 1, "20 vidas a 0")
        }
        val link = Share.link(t)
        println("64 players: ${link.length} chars")
        assertTrue(link.length < Share.QR_MAX_CHARS, "link is ${link.length} chars")
    }

    @Test
    fun linkAndBareCode() {
        val t = played()
        val link = Share.link(t)
        assertTrue(link.startsWith("https://jorgelillo7.github.io/t/#1"))
        assertEquals(t, Share.fromText(link))
        assertEquals(t, Share.fromText(Share.encode(t)))
        // The website's "open in the app" button passes it as ?d= (URL-encoded).
        val viaWebsite = "https://jorgelillo7.github.io/t/?d=" + java.net.URLEncoder.encode(Share.encode(t), "UTF-8")
        assertEquals(t, Share.fromText(viaWebsite))
    }

    @Test
    fun garbageIsNull() {
        assertNull(Share.decode(""))
        assertNull(Share.decode("1notbase64!!"))
        assertNull(Share.decode(Share.encode(played()).dropLast(20)))
        assertNull(Share.fromText("https://example.com/"))
    }

    @Test
    fun aLinkWhoseMatchNamesAMissingPlayerIsRefused() {
        val t = played()
        val broken = t.copy(matches = t.matches.mapIndexed { i, m -> if (i == 0) m.copy(a = 999) else m })
        assertNull(Share.decode(Share.encode(broken)))
    }

    @Test
    fun aLinkBeyondWhatTheAppCreatesIsRefused() {
        val t = played()
        val tooMany = t.copy(players = List(Tournaments.MAX_PLAYERS + 1) { Player(it + 1, "P$it") })
        val longName = t.copy(name = "x".repeat(Share.MAX_NAME + 1))
        val longComment = t.copy(
            matches = t.matches.mapIndexed { i, m ->
                if (i ==
                    0
                ) {
                    m.copy(comment = "y".repeat(500))
                } else {
                    m
                }
            }
        )
        val oddBestOf = t.copy(bestOf = 4)
        val duplicateIds = t.copy(players = t.players.map { it.copy(id = 1) })
        val impossibleScore = t.copy(matches = t.matches.mapIndexed { i, m -> if (i == 0) m.copy(winsA = 99) else m })
        listOf(tooMany, longName, longComment, oddBestOf, duplicateIds, impossibleScore).forEach {
            assertNull(Share.decode(Share.encode(it)))
        }
    }

    /** A crafted link can hold any number in any field: each is refused, and at once. */
    @Test(timeout = 20_000)
    fun aLinkWithAnAbsurdNumberIsRefusedAtOnce() {
        val knockout = played()
        val swiss = Tournaments.create(
            "s1",
            "Suizo",
            20_000,
            names.take(9),
            Format.SWISS,
            topCut = 4,
            random = Random(2)
        )
        val numbers = listOf(Int.MIN_VALUE, -(1 shl 30), -1, 1 shl 30, (1 shl 30) + 1, Int.MAX_VALUE - 1, Int.MAX_VALUE)
        for (t in listOf(knockout, swiss)) {
            fun first(change: Match.() -> Match) = t.copy(
                matches = t.matches.mapIndexed { i, m ->
                    if (i ==
                        0
                    ) {
                        m.change()
                    } else {
                        m
                    }
                }
            )
            for (n in numbers) {
                mapOf(
                    "topCut" to t.copy(topCut = n),
                    "bestOf" to t.copy(bestOf = n),
                    "swissRounds" to t.copy(swissRounds = n),
                    "revision" to t.copy(revision = n),
                    "epochDay" to t.copy(epochDay = n.toLong() shl 32),
                    "player" to t.copy(players = t.players.mapIndexed { i, p -> if (i == 0) p.copy(id = n) else p }),
                    "dropped" to t.copy(dropped = listOf(n)),
                    "round" to first { copy(round = n) },
                    "slot" to first { copy(slot = n) },
                    "a" to first { copy(a = n) },
                    "b" to first { copy(b = n) },
                    "winsA" to first { copy(winsA = n) },
                    "winsB" to first { copy(winsB = n) }
                ).forEach { (field, crafted) ->
                    assertNull(Share.fromText(Share.link(crafted)), "${t.format} $field = $n")
                }
            }
            assertNull(Share.fromText(Share.link(t.copy(players = emptyList()))), "${t.format} without players")
        }
    }

    @Test
    fun everyTournamentTheAppMakesIsWellFormed() {
        assertTrue(Share.isWellFormed(played()))
        val swiss = Tournaments.create(
            "s1",
            "Suizo",
            20_000,
            names.take(9),
            Format.SWISS,
            topCut = 4,
            random = Random(2)
        )
        assertTrue(Share.isWellFormed(swiss))
        val biggest = Tournaments.create(
            "b1",
            "Grande",
            20_000,
            List(Tournaments.MAX_PLAYERS) {
                "J$it"
            },
            Format.ELIMINATION
        )
        assertTrue(Share.isWellFormed(biggest))
    }

    /**
     * Links made by the released app (knockouts of 3, 16 and 64, a Swiss of 9 with a top 4, an odd
     * Swiss played to its most rounds with draws, a Swiss edited after its cut started) still
     * decode, to the same tournament: every field, defaults included, as the released app read it, and
     * the fields added since at their default.
     */
    @Test
    fun linksTheReleasedAppMadeStillDecodeIdentically() {
        val lines = checkNotNull(javaClass.getResource("/released-links.txt")).readText().lines().filter {
            it.isNotBlank()
        }
        lines.chunked(3).forEach { (label, code, content) ->
            val read = checkNotNull(Share.decode(code)) { label }
            assertEquals(content.dropLast(1) + ", dropped=[])", read.toString(), label)
            assertEquals(read, Share.fromText("¡Mira! https://jorgelillo7.github.io/t/#$code"), label)
            assertEquals(code, Share.encode(read), "$label: this app writes the released app's very link")
        }
    }

    /**
     * A crafted link can put a match where no tournament has one: a knockout round past the
     * bracket (round 25 would lay out 2^24 cells), a slot past its round, two matches in one place
     * (the lists key matches by place), a Swiss round past the rounds played, a draw in a
     * knockout. Or a day no calendar shows, a revision about to overflow, a cut as big as the field.
     */
    @Test
    fun aLinkWithAMatchWhereNoTournamentHasOneIsRefused() {
        val t = played()
        val first = t.matches.first()
        fun with(vararg extra: Match) = t.copy(matches = t.matches + extra)
        val swiss = Tournaments.create(
            "s1",
            "Suizo",
            20_000,
            names.take(9),
            Format.SWISS,
            topCut = 4,
            random = Random(2)
        )
        listOf(
            with(Match(Stage.ELIMINATION, 25, 0, 1, 2)),
            with(Match(Stage.ELIMINATION, 5, 0)),
            with(Match(Stage.ELIMINATION, 1, 8, 1, 2)),
            with(first.copy(a = first.b, b = first.a)),
            with(Match(Stage.SWISS, 1, 0, 1, 2)),
            t.copy(
                matches = t.matches.mapIndexed { i, m ->
                    if (i ==
                        0
                    ) {
                        m.copy(winsA = 1, winsB = 1, draw = true)
                    } else {
                        m
                    }
                }
            ),
            t.copy(epochDay = Long.MAX_VALUE),
            t.copy(revision = Int.MAX_VALUE),
            t.copy(swissRounds = 3),
            swiss.copy(matches = swiss.matches + Match(Stage.SWISS, swiss.swissRounds + 1, 0, 1, 2)),
            swiss.copy(matches = swiss.matches + Match(Stage.SWISS, 1, 5, 1, 2)),
            swiss.copy(matches = swiss.matches + Match(Stage.ELIMINATION, 3, 0, 1, 2)),
            swiss.copy(swissRounds = Swiss.maxRounds(9) + 1),
            Tournaments.create("s2", "Suizo", 20_000, names.take(8), Format.SWISS, random = Random(2)).copy(topCut = 8),
            t.copy(matches = t.matches.filter { it.stage == Stage.ELIMINATION && it.round == 2 && it.slot == 3 }),
            t.copy(matches = t.matches.drop(1)),
            swiss.copy(matches = swiss.matches + Match(Stage.ELIMINATION, 1, 0, 1, 2)),
            t.copy(dropped = listOf(1)),
            swiss.copy(dropped = listOf(77)),
            swiss.copy(dropped = listOf(1, 1)),
            swiss.copy(dropped = (1..8).toList())
        ).forEachIndexed { i, crafted ->
            assertNull(Share.decode(Share.encode(crafted)), "crafted link $i")
        }
    }

    /**
     * Whatever the app does to a tournament (results, draws, corrections, cleared results, pairings,
     * undone pairings, redraws, top cuts), of any size and either format, it stays well formed, so
     * it can always be sent.
     */
    @Test
    fun everyStepTheAppTakesStaysWellFormed() {
        val random = Random(11)
        repeat(300) { run ->
            val n = random.nextInt(Tournaments.MIN_PLAYERS, Tournaments.MAX_PLAYERS + 1).let {
                if (run % 3 ==
                    0
                ) {
                    it
                } else {
                    it % 12 + 2
                }
            }
            val format = if (random.nextBoolean()) Format.SWISS else Format.ELIMINATION
            var t = Tournaments.create(
                "r$run",
                "Run $run",
                20_000,
                (1..n).map { "P$it" },
                format,
                bestOf = Tournaments.BEST_OF.random(random),
                swissRounds = random.nextInt(1, Swiss.maxRounds(n) + 1),
                topCut = Tournaments.TOP_CUTS.random(random),
                random = random
            )
            repeat(200) {
                assertTrue(Share.isWellFormed(t), "run $run: $t")
                val needed = Match.needed(t.bestOf)
                val playable = t.matches.filter { it.a != null && it.b != null }
                t = when (random.nextInt(10)) {
                    0, 1, 2 -> Tournaments.pending(t).firstOrNull()?.let { m ->
                        if (random.nextBoolean()) {
                            Tournaments.record(
                                t,
                                m,
                                needed,
                                random.nextInt(needed)
                            )
                        } else {
                            Tournaments.record(t, m, random.nextInt(needed), needed)
                        }
                    } ?: t

                    3 -> playable.randomOrNull(random)?.let { m ->
                        if (m.stage == Stage.SWISS && random.nextBoolean()) {
                            Tournaments.record(t, m, needed - 1, needed - 1, draw = true)
                        } else {
                            Tournaments.record(t, m, needed, 0, "fix")
                        }
                    } ?: t

                    4 -> playable.randomOrNull(random)?.let { Tournaments.clear(t, it) } ?: t

                    5 -> Tournaments.pairNextRound(t, random)

                    6 -> if (random.nextInt(4) == 0) Tournaments.unpairLastRound(t) else Tournaments.draw(t, random)

                    7 -> Tournaments.startTopCut(t)

                    8 -> t.players.random(random).let { p ->
                        if (p.id in t.dropped) Tournaments.comeBack(t, p.id) else Tournaments.drop(t, p.id)
                    }

                    else -> Tournaments.rename(t, "Run", "Chess", mapOf(1 to "Q${random.nextInt(9)}"))
                }
            }
            assertTrue(Share.isWellFormed(t), "run $run: $t")
        }
    }
}
