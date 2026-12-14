package com.maghfira.app

import android.app.Service
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.TypedValue
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView

/// شريط عائم صغير تحت شريط الحالة بيعرض ذكر أو دعاء أو آية، بيتغيّر كل فترة.
class OverlayService : Service() {
    private lateinit var wm: WindowManager
    private var card: LinearLayout? = null
    private var params: WindowManager.LayoutParams? = null
    private val handler = Handler(Looper.getMainLooper())
    private var items: List<String> = emptyList()
    private var index = 0
    private var intervalMs = 120_000L
    private var label: TextView? = null
    private var statusBarPx = 0
    private var cardHeightPx = 0

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val incoming = intent?.getStringArrayListExtra("items") ?: emptyList()
        if (incoming.isNotEmpty()) items = incoming
        intervalMs = ((intent?.getIntExtra("seconds", 120) ?: 120).coerceAtLeast(15)) * 1000L
        if (items.isEmpty()) {
            turnSettingOff()
            stopSelf()
            return START_NOT_STICKY
        }
        if (card == null) show() else setText()
        handler.removeCallbacks(rotate)
        handler.postDelayed(rotate, intervalMs)
        return START_STICKY
    }

    private val rotate = object : Runnable {
        override fun run() {
            if (items.isEmpty()) return
            index = (index + 1) % items.size
            setText()
            handler.postDelayed(this, intervalMs)
        }
    }

    private fun dp(v: Int): Int =
        TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, v.toFloat(), resources.displayMetrics).toInt()

    private fun statusBarHeight(): Int {
        val id = resources.getIdentifier("status_bar_height", "dimen", "android")
        val h = if (id > 0) resources.getDimensionPixelSize(id) else dp(24)
        return h
    }

    private fun screenWidth(): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val b = wm.currentWindowMetrics.bounds
            b.width()
        } else {
            @Suppress("DEPRECATION")
            resources.displayMetrics.widthPixels
        }
    }

    private fun screenHeight(): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            wm.currentWindowMetrics.bounds.height()
        } else {
            @Suppress("DEPRECATION")
            resources.displayMetrics.heightPixels
        }
    }

    private fun show() {
        wm = getSystemService(WINDOW_SERVICE) as WindowManager
        statusBarPx = statusBarHeight()
        cardHeightPx = dp(56)

        val cardView = LinearLayout(this)
        cardView.orientation = LinearLayout.HORIZONTAL
        cardView.gravity = Gravity.CENTER_VERTICAL
        val bg = GradientDrawable()
        bg.setColor(Color.parseColor("#F20F2A22"))
        bg.cornerRadius = dp(16).toFloat()
        bg.setStroke(dp(1), Color.parseColor("#D9BC72"))
        cardView.background = bg
        cardView.setPadding(dp(14), dp(6), dp(6), dp(6))

        val text = TextView(this)
        text.setTextColor(Color.parseColor("#F3EEE2"))
        text.gravity = Gravity.CENTER_VERTICAL
        text.maxLines = 2
        text.ellipsize = android.text.TextUtils.TruncateAt.END
        text.setLineSpacing(0f, 1.15f)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            text.setAutoSizeTextTypeWithDefaults(TextView.AUTO_SIZE_TEXT_TYPE_UNIFORM)
            text.setAutoSizeTextTypeUniformWithConfiguration(11, 17, 1, TypedValue.COMPLEX_UNIT_SP)
        } else {
            text.setTextSize(TypedValue.COMPLEX_UNIT_SP, 14f)
        }
        val lpText = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.MATCH_PARENT, 1f)
        cardView.addView(text, lpText)
        label = text

        val close = TextView(this)
        close.text = "✕"
        close.setTextColor(Color.parseColor("#D9BC72"))
        close.setTextSize(TypedValue.COMPLEX_UNIT_SP, 17f)
        close.gravity = Gravity.CENTER
        close.isClickable = true
        val lpClose = LinearLayout.LayoutParams(dp(44), dp(44))
        cardView.addView(close, lpClose)
        close.setOnClickListener {
            turnSettingOff()
            stopSelf()
        }

        setText()

        val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        else @Suppress("DEPRECATION") WindowManager.LayoutParams.TYPE_PHONE

        val width = screenWidth() - dp(24)
        val lp = WindowManager.LayoutParams(
            width,
            cardHeightPx,
            type,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,
            android.graphics.PixelFormat.TRANSLUCENT
        )
        lp.gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
        lp.x = 0
        lp.y = statusBarPx + dp(8)

        var startX = 0
        var startY = 0
        var downX = 0f
        var downY = 0f
        var moved = false
        cardView.setOnTouchListener { _, e ->
            when (e.action) {
                MotionEvent.ACTION_DOWN -> {
                    startX = lp.x
                    startY = lp.y
                    downX = e.rawX
                    downY = e.rawY
                    moved = false
                    false
                }
                MotionEvent.ACTION_MOVE -> {
                    val dx = (e.rawX - downX).toInt()
                    val dy = (e.rawY - downY).toInt()
                    if (kotlin.math.abs(dx) > dp(6) || kotlin.math.abs(dy) > dp(6)) moved = true
                    lp.x = startX + dx
                    val minY = statusBarPx + dp(4)
                    val maxY = screenHeight() - cardHeightPx - dp(16)
                    lp.y = (startY + dy).coerceIn(minY, maxY)
                    try { wm.updateViewLayout(cardView, lp) } catch (_: Exception) {}
                    moved
                }
                else -> false
            }
        }

        try {
            wm.addView(cardView, lp)
            card = cardView
            params = lp
        } catch (_: Exception) {
            turnSettingOff()
            stopSelf()
        }
    }

    private fun setText() {
        if (items.isEmpty()) return
        label?.text = items[index % items.size]
    }

    /// لما يقفل من الكارت نفسه: بنطفي الإعداد عشان ما يرجعش لوحده.
    private fun turnSettingOff() {
        try {
            val prefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            prefs.edit().putBoolean("flutter.overlayOn", false).apply()
        } catch (_: Exception) {}
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        card?.let { try { wm.removeView(it) } catch (_: Exception) {} }
        card = null
        label = null
        super.onDestroy()
    }
}
