package com.maghfira.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.os.Build
import android.os.IBinder

/// خدمة أمامية خفيفة: بتخلي النظام ما يقفلش التطبيق، فالتنبيهات المجدولة توصل في وقتها.
class KeepAliveService : Service() {
    private val channelId = "keepalive_v1"

    override fun onCreate() {
        super.onCreate()
        val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val ch = NotificationChannel(channelId, "بقاء التطبيق شغال", NotificationManager.IMPORTANCE_MIN)
            ch.description = "بيخلي تنبيهات الأذان والصلاة على النبي توصل في وقتها"
            ch.setShowBadge(false)
            nm.createNotificationChannel(ch)
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val open = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            Notification.Builder(this, channelId) else @Suppress("DEPRECATION") Notification.Builder(this)
        val n = builder
            .setContentTitle("مغفرة شغالة في الخلفية")
            .setContentText("تنبيهات الأذان والصلاة على النبي هتوصل في وقتها")
            .setSmallIcon(R.drawable.ic_notification)
            .setOngoing(true)
            .setContentIntent(open)
            .build()
        startForeground(9901, n)
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
