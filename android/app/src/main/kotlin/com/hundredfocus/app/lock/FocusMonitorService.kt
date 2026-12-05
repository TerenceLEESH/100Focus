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
import android.media.AudioAttributes
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.SystemClock
import android.provider.Settings
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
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
    private var pendingPull: Runnable? = null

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
        pendingPull?.let { handler.removeCallbacks(it) }
        pendingPull = null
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

        // Heads-up first (while still on the distraction app), then pull back.
        postDistractionNudge(fg)
        schedulePullBack(fg)
    }

    private fun schedulePullBack(fromPackage: String) {
        pendingPull?.let { handler.removeCallbacks(it) }
        val task = Runnable {
            pendingPull = null
            val still = currentForegroundPackage()
            // Only pull if user is still away (or Usage Stats lag — pull anyway
            // unless we're already foreground).
            if (still == packageName) {
                FocusShieldPlugin.emitPulledBack(fromPackage)
                return@Runnable
            }
            val intent = Intent(this, MainActivity::class.java).apply {
                addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP,
                )
                putExtra(EXTRA_PULLED_BACK, true)
                putExtra(EXTRA_FROM_PACKAGE, fromPackage)
            }
            startActivity(intent)
        }
        pendingPull = task
        handler.postDelayed(task, PULL_DELAY_MS)
    }

    private fun postDistractionNudge(fromPackage: String) {
        ensureChannels()
        if (!NotificationManagerCompat.from(this).areNotificationsEnabled()) {
            return
        }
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
            .setContentText("Get back to work. Distracted by $fromPackage.")
            .setStyle(
                NotificationCompat.BigTextStyle().bigText(
                    "You left your Commit session. Come back to 100Focus and keep focusing.",
                ),
            )
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(launch)
            .setAutoCancel(true)
            .setOnlyAlertOnce(false)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setDefaults(NotificationCompat.DEFAULT_ALL)
            .setCategory(Notification.CATEGORY_ALARM)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .build()
        val nm = getSystemService(NotificationManager::class.java) ?: return
        // New id each time so OEMs re-alert instead of silently updating.
        nm.notify(NOTIF_NUDGE_ID_BASE + (SystemClock.elapsedRealtime() % 50).toInt(), notification)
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
        // v2 channel: HIGH + bypass DND (priority filter used during Commit).
        // New id so existing installs pick up importance/bypass changes.
        nm.createNotificationChannel(
            NotificationChannel(
                CHANNEL_NUDGE,
                "Focus reminders",
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = "Nags you to return when you leave a Commit session"
                enableVibration(true)
                enableLights(true)
                setSound(
                    Settings.System.DEFAULT_NOTIFICATION_URI,
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_NOTIFICATION_EVENT)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build(),
                )
                setBypassDnd(true)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            },
        )
    }

    private fun stopSelfSafely() {
        pendingPull?.let { handler.removeCallbacks(it) }
        pendingPull = null
        handler.removeCallbacks(tick)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        val nm = getSystemService(NotificationManager::class.java)
        nm?.cancel(NOTIF_NUDGE_ID)
        // Cancel the rotating nudge ids.
        for (i in 0 until 50) {
            nm?.cancel(NOTIF_NUDGE_ID_BASE + i)
        }
        stopSelf()
    }

    companion object {
        const val ACTION_STOP = "com.hundredfocus.app.lock.STOP"
        const val EXTRA_PULLED_BACK = "pulled_back"
        const val EXTRA_FROM_PACKAGE = "from_package"
        private const val CHANNEL_MONITOR = "focus_monitor"
        /** v2 — recreate channel so HIGH + bypass-DND apply on upgrade. */
        private const val CHANNEL_NUDGE = "focus_nudge_v2"
        private const val NOTIF_MONITOR_ID = 1001
        private const val NOTIF_NUDGE_ID = 1002
        private const val NOTIF_NUDGE_ID_BASE = 1100
        private const val POLL_MS = 900L
        /** Let heads-up show on the distraction app before we steal focus. */
        private const val PULL_DELAY_MS = 2200L
        private const val PULL_COOLDOWN_MS = 4000L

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
