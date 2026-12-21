package dev.lzlabs.template

/**
 * Conta toques e o maior combo. Sem dependência do Android, então o teste roda na JVM.
 * O tempo entra por parâmetro para o teste não depender do relógio.
 */
class ComboCounter(private val windowMs: Long = 400) {
    var taps = 0
        private set
    var best = 0
        private set
    private var combo = 0
    private var lastTapMs: Long? = null

    init {
        require(windowMs > 0) { "windowMs deve ser positivo" }
    }

    fun tap(nowMs: Long) {
        val last = lastTapMs
        combo = if (last != null && nowMs - last <= windowMs) combo + 1 else 1
        lastTapMs = nowMs
        taps++
        best = maxOf(best, combo)
    }
}
