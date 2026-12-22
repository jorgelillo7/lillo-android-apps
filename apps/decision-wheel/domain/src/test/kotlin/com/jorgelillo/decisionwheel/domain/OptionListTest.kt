package com.jorgelillo.decisionwheel.domain

import kotlin.test.Test
import kotlin.test.assertEquals

class OptionListTest {
    @Test
    fun aPastedListBecomesItsOptions() {
        assertEquals(listOf("pizza", "sushi", "burger"), OptionList.parse("pizza, sushi,burger"))
        assertEquals(listOf("Ana", "Luis", "Marta"), OptionList.parse("- Ana\n• Luis\r\n\n  Marta  \n"))
        assertEquals(listOf("a", "b"), OptionList.parse("a; b; a;"))
        assertEquals(listOf("Fish and chips"), OptionList.parse(" Fish and chips "))
        assertEquals(listOf("1,5 km", "3 km"), OptionList.parse("1,5 km, 3 km"))
        assertEquals(emptyList(), OptionList.parse(" , ;\n"))
    }

    @Test
    fun anOptionIsChangedInItsPlaceUnlessTheNewTextIsBlankOrTaken() {
        val options = listOf("Pizza", "Sushi", "Tacos")
        assertEquals(listOf("Pizza", "Ramen", "Tacos"), OptionList.rename(options, "Sushi", " Ramen "))
        assertEquals(options, OptionList.rename(options, "Sushi", "  "))
        assertEquals(options, OptionList.rename(options, "Sushi", "Pizza"))
        assertEquals(options, OptionList.rename(options, "Sushi", "Sushi"))
    }
}
