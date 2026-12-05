package com.hundredfocus.app.lock

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.SystemClock
import androidx.core.app.NotificationCompat
import com.hundredfocus.app.MainActivity
import com.hundredfocus.app.R

/**
 * Foreground monitor: while a Commit session is armed, if a non-allowlisted
 * package becomes the foreground app, nudge the user and bring 100Focus back.
 */
class FocusMonitorService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private var allow = emptySet<String>()
    private var lastPullMs = 0L

    private val tick = object : Runnable {
        override fun run() {
            try {
                enforceForeground()
            } catch (_: Exception) {
                // Keep looping; transient UsageStats failures are expected.
            }
            handler.postDelayed(this, POLL_MS)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP -> {
                stopSelfSafely()
                return START_NOT_STICKY
            }
            else -> {
                allow = ShieldAllowlist.allowedPackages(this)
                startAsForeground()
                handler.removeCallbacks(tick)
                handler.post(tick)
            }
        }
        return START_STICKY
    }

    override fun onDestroy() {
        handler.removeCallbacks(tick)
        super.onDestroy()
    }

    private fun startAsForeground() {
        ensureChannels()
        val launch = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_REORDER_TO_FRONT
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val notification: Notification = NotificationCompat.Builder(this, CHANNEL_MONITOR)
            .setContentTitle("100Focus session armed")
            .setContentText("Distraction apps are pulled back. Incoming calls can still ring.")
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(launch)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setCategory(Notification.CATEGORY_SERVICE)
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIF_MONITOR_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            @Suppress("DEPRECATION")
            startForeground(NOTIF_MONITOR_ID, notification)
        }
    }

    private fun enforceForeground() {
        val fg = currentForegroundPackage() ?: return
        if (fg in allow) return
        val now = SystemClock.elapsedRealtime()
        if (now - lastPullMs < PULL_COOLDOWN_MS) return
        lastPullMs = now

        postDistractionNudge(fg)

        val intent = Intent(this, MainActivity::class.java).apply {
            addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP,
            )
            putExtra(EXTRA_PULLED_BACK, true)
            putExtra(EXTRA_FROM_PACKAGE, fg)
        }
        startActivity(intent)
    }

    private fun postDistractionNudge(fromPackage: String) {
        ensureChannels()
        val launch = PendingIntent.getActivity(
            this,
            1,
            Intent(this, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_REORDER_TO_FRONT
                putExtra(EXTRA_PULLED_BACK, true)
                putExtra(EXTRA_FROM_PACKAGE, fromPackage)
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val notification = NotificationCompat.Builder(this, CHANNEL_NUDGE)
            .setContentTitle("Hey — still focusing")
            .setContentText("Get back to work. Distractions by $fromPackage.")
            .setStyle(
                NotificationCompat.BigTextStyle().bigText(
                    "You left your Commit session. Come back to 100Focus and keep focusing.",
                ),
            )
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(launch)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(Notification.CATEGORY_REMINDER)
            .build()
        val nm = getSystemService(NotificationManager::class.java) ?: return
        nm.notify(NOTIF_NUDGE_ID, notification)
    }

    private fun currentForegroundPackage(): String? {
        val usm = getSystemService(UsageStatsManager::class.java) ?: return null
        val end = System.currentTimeMillis()
        val begin = end - 8_000L
        val events = usm.queryEvents(begin, end) ?: return null
        val event = UsageEvents.Event()
        var lastPkg: String? = null
        var lastTs = 0L
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val type = event.eventType
            val isMoveToFg =
                type == UsageEvents.Event.MOVE_TO_FOREGROUND ||
                    (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
                        type == UsageEvents.Event.ACTIVITY_RESUMED)
            if (!isMoveToFg) continue
            if (event.timeStamp >= lastTs) {
                lastTs = event.timeStamp
                lastPkg = event.packageName
            }
        }
        return lastPkg
    }

    private fun ensureChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val nm = getSystemService(NotificationManager::class.java) ?: return
        nm.createNotificationChannel(
            NotificationChannel(
                CHANNEL_MONITOR,
                "Focus session",
                NotificationManager.IMPORTANCE_LOW,
            ).apply {
                description = "Shown while 100Focus Commit shields are armed"
                setShowBadge(false)
            },
        )
        nm.createNotificationChannel(
            NotificationChannel(
                CHANNEL_NUDGE,
                "Focus reminders",
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = "Nags you to return when you leave a Commit session"
                enableVibration(true)
            },
        )
    }

    private fun stopSelfSafely() {
        handler.removeCallbacks(tick)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        // Clear any leftover nudge when session ends.
        getSystemService(NotificationManager::class.java)?.cancel(NOTIF_NUDGE_ID)
        stopSelf()
    }

    companion object {
        const val ACTION_STOP = "com.hundredfocus.app.lock.STOP"
        const val EXTRA_PULLED_BACK = "pulled_back"
        const val EXTRA_FROM_PACKAGE = "from_package"
        private const val CHANNEL_MONITOR = "focus_monitor"
        private const val CHANNEL_NUDGE = "focus_nudge"
        private const val NOTIF_MONITOR_ID = 1001
        private const val NOTIF_NUDGE_ID = 1002
        private const val POLL_MS = 900L
        private const val PULL_COOLDOWN_MS = 1500L

        fun start(context: Context) {
            val intent = Intent(context, FocusMonitorService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun stop(context: Context) {
            val intent = Intent(context, FocusMonitorService::class.java).apply {
                action = ACTION_STOP
            }
            context.startService(intent)
            context.stopService(Intent(context, FocusMonitorService::class.java))
        }
    }
}
