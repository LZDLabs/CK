package dev.lzlabs.template

import org.junit.Assert.assertEquals
import org.junit.Test

class ComboCounterTest {
    @Test
    fun comboQuebraForaDaJanela() {
        val counter = ComboCounter(windowMs = 100)
        listOf(0L, 100L, 150L, 400L).forEach(counter::tap)
        assertEquals(4, counter.taps)
        assertEquals(3, counter.best)
    }

    @Test(expected = IllegalArgumentException::class)
    fun janelaInvalidaFalha() {
        ComboCounter(windowMs = 0)
    }
}
