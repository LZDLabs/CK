package dev.lzlabs.clock

import java.time.LocalDate
import java.time.LocalTime
import java.time.format.DateTimeFormatter
import java.util.Locale

object ClockFormat {
    private val brazilianPortuguese = Locale("pt", "BR")

    fun time(value: LocalTime, use24Hour: Boolean): String {
        val pattern = if (use24Hour) "HH:mm:ss" else "hh:mm:ss a"
        return value.format(DateTimeFormatter.ofPattern(pattern, brazilianPortuguese))
    }

    fun date(value: LocalDate): String {
        val formatted = value.format(
            DateTimeFormatter.ofPattern("EEEE, d 'de' MMMM", brazilianPortuguese)
        )
        return formatted.replaceFirstChar {
            if (it.isLowerCase()) it.titlecase(brazilianPortuguese) else it.toString()
        }
    }

    fun stopwatch(elapsedMs: Long): String {
        val safeMs = elapsedMs.coerceAtLeast(0L)
        val minutes = safeMs / 60_000L
        val seconds = (safeMs / 1_000L) % 60L
        val centiseconds = (safeMs % 1_000L) / 10L
        return String.format(Locale.ROOT, "%02d:%02d.%02d", minutes, seconds, centiseconds)
    }

    fun timer(remainingMs: Long): String {
        val totalSeconds = (remainingMs.coerceAtLeast(0L) + 999L) / 1_000L
        val minutes = totalSeconds / 60L
        val seconds = totalSeconds % 60L
        return String.format(Locale.ROOT, "%02d:%02d", minutes, seconds)
    }
}
