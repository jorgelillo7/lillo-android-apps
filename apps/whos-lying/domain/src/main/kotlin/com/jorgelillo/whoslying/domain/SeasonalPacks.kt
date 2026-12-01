package com.jorgelillo.whoslying.domain

import java.time.LocalDate
import java.time.MonthDay

/** The days of the year a seasonal pack is offered, both ends included; it may cross New Year. */
data class Season(val first: MonthDay, val last: MonthDay) {
    operator fun contains(date: LocalDate): Boolean {
        val day = MonthDay.from(date)
        return if (first <= last) day in first..last else day >= first || day <= last
    }
}

/** A pack that ships in the app but is only offered during [season]. */
data class SeasonalPack(val season: Season, val pack: WordPack)

/**
 * Packs dated by the calendar ([spanishSeasonal], [englishSeasonal]): in their season they join the
 * built-in packs, first in the lists and with a "new" tag; out of it they are not offered at all.
 */
object SeasonalPacks {
    /** December and the days up to Epiphany, when Spanish homes still have the tree up. */
    val CHRISTMAS = Season(MonthDay.of(12, 1), MonthDay.of(1, 6))

    fun all(language: String): List<SeasonalPack> = if (language == "es") spanishSeasonal else englishSeasonal

    fun inSeason(language: String, today: LocalDate): List<WordPack> =
        all(language).filter { today in it.season }.map { it.pack }

    /** Whether [pack] is one of the dated built-in packs (a group's own copy of one is not). */
    fun isSeasonal(pack: WordPack): Boolean = !pack.custom && all("en").any { it.pack.id == pack.id }

    /** The season of the built-in pack [id], if it is a seasonal one. */
    fun seasonOf(id: String): Season? = all("en").firstOrNull { it.pack.id == id }?.season
}

private val spanishSeasonal = listOf(
    SeasonalPack(
        SeasonalPacks.CHRISTMAS,
        WordPacks.pack(
            "christmas",
            "Navidad",
            "🎄",
            """
            Turrón / Polvorón / Mantecado
            Belén viviente / Pesebre / Portal de Belén
            Paje real / Cartero real / Rey Mago
            Zambomba / Pandereta / Castañuelas
            Bola de Navidad / Espumillón / Estrella del árbol
            Muñeco de nieve / Iglú / Ángel de nieve
            Trineo / Esquís / Raquetas de nieve
            Calcetín navideño / Bota de Navidad / Saco de regalos
            Elfo / Gnomo / Duende
            Cascabel / Campana / Sonajero
            Estrella de Belén / Cometa / Estrella fugaz
            Mazapán / Peladillas / Turrón de chocolate
            Nochebuena / Nochevieja / Día de Navidad
            Melchor / Gaspar / Baltasar
            Oro / Incienso / Mirra
            Carbón dulce / Regaliz / Piruleta
            Jersey navideño / Pijama de invierno / Chaqueta de punto
            Luces de Navidad / Guirnalda / Farolillos
            Pista de hielo / Pista de esquí / Patinaje sobre ruedas
            Chocolate caliente / Café con leche / Leche con miel
            Postal navideña / Tarjeta de felicitación / Carta
            Mercadillo de Navidad / Mercado de artesanía / Rastro
            Castañas asadas / Boniato asado / Palomitas
            Película navideña / Especial de Navidad / Cuento de Navidad
            Copo de nieve / Carámbano / Escarcha
            Abeto / Pino / Ciprés
            Vacaciones de Navidad / Puente / Fin de semana largo
            Polo Norte / Laponia / Groenlandia
            Corona de Adviento / Corona de la puerta / Vela
            Guerra de bolas de nieve / Guerra de almohadas / Guerra de agua
            Chimenea / Estufa / Brasero
            Hombre de jengibre / Casita de jengibre / Galleta de mantequilla
            """
        )
    )
)

private val englishSeasonal = listOf(
    SeasonalPack(
        SeasonalPacks.CHRISTMAS,
        WordPacks.pack(
            "christmas",
            "Christmas",
            "🎄",
            """
            Gingerbread man / Gingerbread house / Sugar cookie
            Candy cane / Lollipop / Peppermint
            Santa's workshop / Toy factory / Post office
            Carol singing / Choir concert / Talent show
            Bauble / Tinsel / Tree topper
            Snowman / Igloo / Snow angel
            Sleigh / Sled / Snowshoes
            Stocking / Sock / Gift bag
            Elf / Gnome / Pixie
            Jingle bells / Church bells / Wind chimes
            Star of Bethlehem / Comet / Shooting star
            Marzipan / Fudge / Nougat
            Christmas Eve / New Year's Eve / Boxing Day
            Nativity play / School play / Pantomime
            Melchior / Caspar / Balthazar
            Gold / Frankincense / Myrrh
            Christmas jumper / Winter pyjamas / Cardigan
            Fairy lights / Garland / Lanterns
            Ice rink / Ski slope / Roller rink
            Hot chocolate / Warm milk / Herbal tea
            Christmas card / Postcard / Thank-you note
            Christmas market / Craft fair / Flea market
            Roasted chestnuts / Toasted marshmallows / Popcorn
            Christmas movie / Christmas special / Holiday cartoon
            Snowflake / Icicle / Frost
            Fir tree / Pine tree / Cypress
            Christmas holidays / Long weekend / Half term
            North Pole / Lapland / Greenland
            Advent wreath / Door wreath / Candle
            Snowball fight / Pillow fight / Water fight
            Fireplace / Stove / Campfire
            Mince pie / Christmas pudding / Yule log
            """
        )
    )
)
