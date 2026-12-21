package dev.lzlabs.template

import android.app.Activity
import android.os.Bundle
import android.os.SystemClock
import android.view.Gravity
import android.widget.TextView

class MainActivity : Activity() {
    private val counter = ComboCounter()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val label = TextView(this).apply {
            gravity = Gravity.CENTER
            textSize = 24f
        }
        fun render() {
            label.text = getString(R.string.tap_count, counter.taps, counter.best)
        }
        label.setOnClickListener {
            // Relógio monotônico: não anda para trás se o usuário mudar a hora.
            counter.tap(SystemClock.elapsedRealtime())
            render()
        }
        render()
        setContentView(label)
    }
}
