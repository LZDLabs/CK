package dev.lzlabs.clock

import android.app.Activity
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.Gravity
import android.view.View
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.Space
import android.widget.TextView
import java.time.LocalDate
import java.time.LocalTime
import java.time.ZoneId
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.sin

class MainActivity : Activity() {
    private enum class Screen { CLOCK, STOPWATCH, TIMER }

    private val handler = Handler(Looper.getMainLooper())
    private val preferences by lazy { getSharedPreferences("clock-settings", MODE_PRIVATE) }
    private var screen = Screen.CLOCK
    private var use24Hour = true

    private var clockFace: ClockFaceView? = null
    private var clockValue: TextView? = null
    private var dateValue: TextView? = null
    private var zoneValue: TextView? = null
    private var stopwatchValue: TextView? = null
    private var stopwatchButton: TextView? = null
    private var timerValue: TextView? = null
    private var timerButton: TextView? = null

    private var stopwatchStartedAt = 0L
    private var stopwatchAccumulated = 0L
    private var stopwatchRunning = false

    private var timerDurationMs = 5 * 60_000L
    private var timerRemainingMs = timerDurationMs
    private var timerEndsAt = 0L
    private var timerRunning = false

    private val ticker = object : Runnable {
        override fun run() {
            refreshValues()
            handler.postDelayed(this, 100L)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        use24Hour = preferences.getBoolean("format_24h", true)
        window.statusBarColor = BG
        window.navigationBarColor = BG
        render()
    }

    override fun onResume() {
        super.onResume()
        handler.removeCallbacks(ticker)
        handler.post(ticker)
    }

    override fun onPause() {
        handler.removeCallbacks(ticker)
        super.onPause()
    }

    override fun onDestroy() {
        handler.removeCallbacks(ticker)
        super.onDestroy()
    }

    private fun render() {
        clockFace = null
        clockValue = null
        dateValue = null
        zoneValue = null
        stopwatchValue = null
        stopwatchButton = null
        timerValue = null
        timerButton = null

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(BG)
            setPadding(dp(22), dp(18), dp(22), dp(12))
        }
        val scroll = ScrollView(this).apply { isFillViewport = true }
        val body = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        scroll.addView(body)
        root.addView(scroll, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f
        ))

        val header = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(0, 0, 0, dp(18))
        }
        header.addView(label("LZ CLOCK", 14f, ACCENT, true))
        header.addView(label("SEU TEMPO, NO SEU RITMO.", 11f, MUTED, true))
        body.addView(header)

        when (screen) {
            Screen.CLOCK -> showClock(body)
            Screen.STOPWATCH -> showStopwatch(body)
            Screen.TIMER -> showTimer(body)
        }

        val navigation = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
            setPadding(0, dp(12), 0, dp(4))
        }
        navigation.addView(navButton("RELÓGIO", Screen.CLOCK), weightedButtonParams())
        navigation.addView(navButton("CRONÔMETRO", Screen.STOPWATCH), weightedButtonParams())
        navigation.addView(navButton("TIMER", Screen.TIMER), weightedButtonParams())
        root.addView(navigation)
        setContentView(root)
        refreshValues()
    }

    private fun showClock(parent: LinearLayout) {
        parent.addView(label("HORÁRIO LOCAL", 12f, ACCENT, true))
        addGap(parent, 8)
        val face = ClockFaceView(this)
        clockFace = face
        parent.addView(face, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT, dp(218)
        ))
        addGap(parent, 4)

        val timeView = label("--:--:--", 48f, WHITE, true).apply {
            gravity = Gravity.CENTER
            letterSpacing = 0.02f
        }
        clockValue = timeView
        parent.addView(timeView)

        val dateView = label("", 14f, SOFT, false).apply { gravity = Gravity.CENTER }
        dateValue = dateView
        parent.addView(dateView)
        addGap(parent, 18)

        val formatRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }
        formatRow.addView(label("FORMATO DE 24 HORAS", 12f, MUTED, true),
            LinearLayout.LayoutParams(0, dp(48), 1f))
        formatRow.addView(actionButton(if (use24Hour) "24H  ✓" else "12H  ✓", true) {
            use24Hour = !use24Hour
            preferences.edit().putBoolean("format_24h", use24Hour).apply()
            render()
        }, LinearLayout.LayoutParams(dp(92), dp(44)))
        parent.addView(formatRow)

        addGap(parent, 16)
        val zoneCard = panel()
        zoneCard.addView(label("FUSO HORÁRIO", 10f, MUTED, true))
        val zone = label("", 14f, WHITE, true)
        zoneValue = zone
        zoneCard.addView(zone)
        parent.addView(zoneCard)
        addGap(parent, 10)
        parent.addView(label("O relógio acompanha automaticamente a hora do aparelho.",
            12f, MUTED, false))
    }

    private fun showStopwatch(parent: LinearLayout) {
        parent.addView(label("CRONÔMETRO", 12f, ACCENT, true))
        addGap(parent, 26)
        val value = label("00:00.00", 46f, WHITE, true).apply { gravity = Gravity.CENTER }
        stopwatchValue = value
        parent.addView(value)
        addGap(parent, 10)
        parent.addView(label("Medição contínua usando o relógio monotônico do Android.",
            13f, MUTED, false).apply { gravity = Gravity.CENTER })
        addGap(parent, 36)

        val buttons = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        val start = actionButton(if (stopwatchRunning) "PAUSAR" else "INICIAR", true) {
            toggleStopwatch()
        }
        stopwatchButton = start
        buttons.addView(start, weightedActionParams())
        buttons.addView(actionButton("ZERAR", false) {
            stopwatchRunning = false
            stopwatchAccumulated = 0L
            stopwatchStartedAt = 0L
            refreshValues()
        }, weightedActionParams())
        parent.addView(buttons)
    }

    private fun showTimer(parent: LinearLayout) {
        parent.addView(label("TEMPORIZADOR", 12f, ACCENT, true))
        addGap(parent, 26)
        val value = label("05:00", 52f, WHITE, true).apply { gravity = Gravity.CENTER }
        timerValue = value
        parent.addView(value)
        addGap(parent, 10)
        parent.addView(label("Escolha uma duração e inicie a contagem.",
            13f, MUTED, false).apply { gravity = Gravity.CENTER })
        addGap(parent, 28)

        val presets = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        listOf(1, 5, 10).forEach { minutes ->
            presets.addView(actionButton("$minutes MIN", timerDurationMs == minutes * 60_000L) {
                if (!timerRunning) {
                    timerDurationMs = minutes * 60_000L
                    timerRemainingMs = timerDurationMs
                    render()
                }
            }, weightedActionParams())
        }
        parent.addView(presets)
        addGap(parent, 14)

        val buttons = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        val start = actionButton(if (timerRunning) "PAUSAR" else "INICIAR", true) {
            toggleTimer()
        }
        timerButton = start
        buttons.addView(start, weightedActionParams())
        buttons.addView(actionButton("REINICIAR", false) {
            timerRunning = false
            timerRemainingMs = timerDurationMs
            refreshValues()
        }, weightedActionParams())
        parent.addView(buttons)
    }

    private fun toggleStopwatch() {
        if (stopwatchRunning) {
            stopwatchAccumulated += SystemClock.elapsedRealtime() - stopwatchStartedAt
            stopwatchRunning = false
        } else {
            stopwatchStartedAt = SystemClock.elapsedRealtime()
            stopwatchRunning = true
        }
        refreshValues()
        stopwatchButton?.text = if (stopwatchRunning) "PAUSAR" else "INICIAR"
    }

    private fun toggleTimer() {
        if (timerRunning) {
            timerRemainingMs = (timerEndsAt - SystemClock.elapsedRealtime()).coerceAtLeast(0L)
            timerRunning = false
        } else if (timerRemainingMs > 0L) {
            timerEndsAt = SystemClock.elapsedRealtime() + timerRemainingMs
            timerRunning = true
        } else {
            timerRemainingMs = timerDurationMs
            timerEndsAt = SystemClock.elapsedRealtime() + timerRemainingMs
            timerRunning = true
        }
        refreshValues()
        timerButton?.text = if (timerRunning) "PAUSAR" else "INICIAR"
    }

    private fun refreshValues() {
        when (screen) {
            Screen.CLOCK -> {
                val now = LocalTime.now()
                clockValue?.text = ClockFormat.time(now, use24Hour)
                dateValue?.text = ClockFormat.date(LocalDate.now())
                zoneValue?.text = ZoneId.systemDefault().id
                clockFace?.invalidate()
            }
            Screen.STOPWATCH -> {
                val elapsed = stopwatchAccumulated +
                    if (stopwatchRunning) SystemClock.elapsedRealtime() - stopwatchStartedAt else 0L
                stopwatchValue?.text = ClockFormat.stopwatch(elapsed)
                stopwatchButton?.text = if (stopwatchRunning) "PAUSAR" else "INICIAR"
            }
            Screen.TIMER -> {
                if (timerRunning) {
                    timerRemainingMs = (timerEndsAt - SystemClock.elapsedRealtime()).coerceAtLeast(0L)
                    if (timerRemainingMs == 0L) timerRunning = false
                }
                timerValue?.text = ClockFormat.timer(timerRemainingMs)
                timerButton?.text = if (timerRunning) "PAUSAR" else "INICIAR"
            }
        }
    }

    private fun navButton(title: String, target: Screen): TextView =
        TextView(this).apply {
            text = title
            textSize = 10f
            gravity = Gravity.CENTER
            setTextColor(if (screen == target) ACCENT else MUTED)
            typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
            setPadding(dp(2), dp(12), dp(2), dp(12))
            isClickable = true
            isFocusable = true
            contentDescription = "Abrir $title"
            setOnClickListener {
                screen = target
                render()
            }
        }

    private fun actionButton(title: String, primary: Boolean, onClick: () -> Unit): TextView =
        TextView(this).apply {
            text = title
            textSize = 12f
            gravity = Gravity.CENTER
            setTextColor(if (primary) BG else WHITE)
            typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
            background = rounded(if (primary) ACCENT else CARD_ALT)
            setPadding(dp(10), dp(12), dp(10), dp(12))
            isClickable = true
            isFocusable = true
            setOnClickListener { onClick() }
        }

    private fun label(value: String, size: Float, color: Int, bold: Boolean): TextView =
        TextView(this).apply {
            text = value
            textSize = size
            setTextColor(color)
            typeface = Typeface.create(
                "sans-serif", if (bold) Typeface.BOLD else Typeface.NORMAL
            )
        }

    private fun panel(): LinearLayout = LinearLayout(this).apply {
        orientation = LinearLayout.VERTICAL
        background = rounded(CARD)
        setPadding(dp(16), dp(14), dp(16), dp(14))
    }

    private fun rounded(color: Int): GradientDrawable =
        GradientDrawable().apply {
            setColor(color)
            cornerRadius = dp(18).toFloat()
        }

    private fun addGap(parent: LinearLayout, height: Int) {
        parent.addView(Space(this), LinearLayout.LayoutParams(1, dp(height)))
    }

    private fun weightedButtonParams() =
        LinearLayout.LayoutParams(0, dp(48), 1f)

    private fun weightedActionParams() =
        LinearLayout.LayoutParams(0, dp(52), 1f).apply {
            marginStart = dp(5)
            marginEnd = dp(5)
        }

    private fun dp(value: Int): Int =
        (value * resources.displayMetrics.density).toInt()

    private class ClockFaceView(context: android.content.Context) : View(context) {
        private val paint = Paint(Paint.ANTI_ALIAS_FLAG)

        override fun onDraw(canvas: Canvas) {
            super.onDraw(canvas)
            val cx = width / 2f
            val cy = height / 2f
            val radius = min(cx, cy) * 0.88f

            paint.style = Paint.Style.STROKE
            paint.strokeWidth = 2.4f
            paint.color = CARD_ALT
            canvas.drawCircle(cx, cy, radius, paint)

            for (mark in 0 until 60) {
                val angle = Math.toRadians(mark * 6.0 - 90.0)
                val major = mark % 5 == 0
                val outer = radius - 7f
                val inner = outer - if (major) 13f else 6f
                paint.strokeWidth = if (major) 2.8f else 1.3f
                paint.color = if (major) SOFT else MUTED
                canvas.drawLine(
                    cx + cos(angle).toFloat() * inner,
                    cy + sin(angle).toFloat() * inner,
                    cx + cos(angle).toFloat() * outer,
                    cy + sin(angle).toFloat() * outer,
                    paint
                )
            }

            val now = LocalTime.now()
            val second = now.second + now.nano / 1_000_000_000.0
            val minute = now.minute + second / 60.0
            val hour = (now.hour % 12) + minute / 60.0
            drawHand(canvas, cx, cy, Math.toRadians(hour * 30.0 - 90.0), radius * 0.47f, 6f, WHITE)
            drawHand(canvas, cx, cy, Math.toRadians(minute * 6.0 - 90.0), radius * 0.68f, 4f, SOFT)
            drawHand(canvas, cx, cy, Math.toRadians(second * 6.0 - 90.0), radius * 0.76f, 2f, ACCENT)

            paint.style = Paint.Style.FILL
            paint.color = ACCENT
            canvas.drawCircle(cx, cy, 5f, paint)
        }

        private fun drawHand(
            canvas: Canvas, cx: Float, cy: Float, angle: Double,
            length: Float, thickness: Float, color: Int
        ) {
            paint.style = Paint.Style.STROKE
            paint.strokeCap = Paint.Cap.ROUND
            paint.strokeWidth = thickness
            paint.color = color
            canvas.drawLine(
                cx, cy,
                cx + cos(angle).toFloat() * length,
                cy + sin(angle).toFloat() * length,
                paint
            )
        }
    }

    companion object {
        private val BG = Color.rgb(10, 10, 16)
        private val CARD = Color.rgb(24, 24, 34)
        private val CARD_ALT = Color.rgb(38, 35, 54)
        private val ACCENT = Color.rgb(184, 156, 255)
        private val WHITE = Color.rgb(246, 244, 255)
        private val SOFT = Color.rgb(205, 199, 220)
        private val MUTED = Color.rgb(137, 133, 153)
    }
}
