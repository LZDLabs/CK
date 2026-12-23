package dev.lzlabs.clock

import org.junit.Assert.assertEquals
import org.junit.Test
import java.time.LocalTime

class ClockFormatTest {
    @Test
    fun formats24HourTime() {
        assertEquals("13:05:09", ClockFormat.time(LocalTime.of(13, 5, 9), true))
    }

    @Test
    fun formatsStopwatchWithHundredths() {
        assertEquals("02:03.45", ClockFormat.stopwatch(123_450L))
    }

    @Test
    fun clampsNegativeDurationsToZero() {
        assertEquals("00:00", ClockFormat.timer(-500L))
        assertEquals("00:00.00", ClockFormat.stopwatch(-500L))
    }

    @Test
    fun roundsTimerUpToTheNextSecond() {
        assertEquals("01:01", ClockFormat.timer(60_001L))
    }
}
