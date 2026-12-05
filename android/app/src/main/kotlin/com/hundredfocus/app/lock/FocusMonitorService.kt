package com.hundredfocus.app.lock

import android.app.ActivityManager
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
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import com.hundredfocus.app.MainActivity
import com.hundredfocus.app.R

/**
 * Foreground monitor while a Commit session is armed:
 * - Home / launcher → pull 100Focus back immediately
 * - Other distraction apps → Fibonacci reminders (5→3→2→1→1 min); tap to return
 * - Dialer / phone stack stay exempt for incoming calls
 */
class FocusMonitorService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private var allow = emptySet<String>()

    /** Accumulated distraction ms in *other apps* (not home). */
    private var distractedAccumMs = 0L
    private var runningSinceMs: Long? = null
    private var nextReminderIndex = 0
    private var lastHomePullMs = 0L
    private var pendingHomePull: Runnable? = null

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
                resetDistractionClock()
                startAsForeground()
                handler.removeCallbacks(tick)
                handler.post(tick)
            }
        }
        return START_STICKY
    }

    override fun onDestroy() {
        pendingHomePull?.let { handler.removeCallbacks(it) }
        pendingHomePull = null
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
            .setContentText("Home → pull back. Other apps → reminders. Calls OK.")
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
        val now = SystemClock.elapsedRealtime()

        when {
            fg == packageName -> {
                // Back in 100Focus — reset away-app Fibonacci clock.
                resetDistractionClock()
            }
            fg in allow -> {
                // Dialer / SystemUI / settings: pause without resetting.
                pauseDistractionSegment(now)
            }
            ShieldAllowlist.isHomeLauncher(this, fg) -> {
                // Swiped to home — bring Commit back. Don't run Fibonacci here.
                pauseDistractionSegment(now)
                pullBackFromHome()
            }
            else -> {
                // Another app — Fibonacci reminder schedule only (no auto pull-back).
                if (runningSinceMs == null) {
                    runningSinceMs = now
                }
                val elapsed = distractedAccumMs + (now - (runningSinceMs ?: now))
                while (
                    nextReminderIndex < REMINDER_CUMULATIVE_MS.size &&
                    elapsed >= REMINDER_CUMULATIVE_MS[nextReminderIndex]
                ) {
                    val step = nextReminderIndex + 1
                    val gapMin = REMINDER_GAPS_MIN[nextReminderIndex]
                    val totalMin = REMINDER_CUMULATIVE_MS[nextReminderIndex] / 60_000L
                    postDistractionNudge(
                        step = step,
                        gapMinutes = gapMin,
                        totalMinutes = totalMin.toInt(),
                        fromPackage = fg,
                    )
                    nextReminderIndex++
                }
            }
        }
    }

    private fun pullBackFromHome() {
        val now = SystemClock.elapsedRealtime()
        if (now - lastHomePullMs < HOME_PULL_COOLDOWN_MS) return
        lastHomePullMs = now

        pendingHomePull?.let { handler.removeCallbacks(it) }
        val task = Runnable {
            pendingHomePull = null
            val still = currentForegroundPackage()
            if (still == packageName) {
                FocusShieldPlugin.emitPulledBack("home")
                return@Runnable
            }
            // If UsageStats already shows a non-home distraction app, skip —
            // Fibonacci path owns that case.
            if (still != null &&
                still != packageName &&
                still !in allow &&
                !ShieldAllowlist.isHomeLauncher(this, still)
            ) {
                Log.i(TAG, "skip home pull; foreground is $still")
                return@Runnable
            }
            Log.i(TAG, "home pull-back (still=$still)")
            bringOwnTaskToFront(fromLabel = "home")
        }
        pendingHomePull = task
        // Small delay so the home transition settles, then reclaim focus.
        handler.postDelayed(task, HOME_PULL_DELAY_MS)
    }

    /**
     * Bring 100Focus forward. Prefer [ActivityManager.AppTask.moveToFront]
     * (works from an FGS when [startActivity] is blocked by BAL rules).
     */
    private fun bringOwnTaskToFront(fromLabel: String) {
        FocusShieldPlugin.emitPulledBack(fromLabel)

        var moved = false
        try {
            val am = getSystemService(ACTIVITY_SERVICE) as ActivityManager
            val tasks = am.appTasks
            if (tasks.isNotEmpty()) {
                tasks[0].moveToFront()
                moved = true
            }
        } catch (e: Exception) {
            Log.w(TAG, "AppTask.moveToFront failed", e)
        }

        val launch = Intent(this, MainActivity::class.java).apply {
            addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP or
                    Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED,
            )
            putExtra(EXTRA_PULLED_BACK, true)
            putExtra(EXTRA_FROM_PACKAGE, fromLabel)
        }

        // Always try startActivity as well (some OEMs need both).
        try {
            startActivity(launch)
            moved = true
        } catch (e: Exception) {
            Log.w(TAG, "startActivity pull-back failed", e)
        }

        // If BAL still blocked us, fire a full-screen / high-priority nudge
        // so the user (or the system) can bring Focus back.
        if (!moved || !isOwnAppForeground()) {
            postHomePullNotification(launch)
        }
    }

    private fun isOwnAppForeground(): Boolean {
        return currentForegroundPackage() == packageName
    }

    private fun postHomePullNotification(launch: Intent) {
        ensureChannels()
        if (!NotificationManagerCompat.from(this).areNotificationsEnabled()) return
        val pi = PendingIntent.getActivity(
            this,
            90,
            launch,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val notification = NotificationCompat.Builder(this, CHANNEL_NUDGE)
            .setContentTitle("Back to focus")
            .setContentText("Home detected — tap to return to Commit.")
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(pi)
            .setFullScreenIntent(pi, true)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setCategory(Notification.CATEGORY_ALARM)
            .setDefaults(NotificationCompat.DEFAULT_ALL)
            .build()
        getSystemService(NotificationManager::class.java)
            ?.notify(NOTIF_HOME_PULL_ID, notification)

        // Also try sending the PendingIntent directly (sometimes bypasses BAL).
        try {
            pi.send()
        } catch (e: Exception) {
            Log.w(TAG, "PendingIntent.send failed", e)
        }
    }

    private fun pauseDistractionSegment(now: Long) {
        val start = runningSinceMs ?: return
        distractedAccumMs += now - start
        runningSinceMs = null
    }

    private fun resetDistractionClock() {
        distractedAccumMs = 0L
        runningSinceMs = null
        nextReminderIndex = 0
    }

    private fun postDistractionNudge(
        step: Int,
        gapMinutes: Int,
        totalMinutes: Int,
        fromPackage: String,
    ) {
        ensureChannels()
        if (!NotificationManagerCompat.from(this).areNotificationsEnabled()) {
            return
        }
        val launch = PendingIntent.getActivity(
            this,
            step,
            Intent(this, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_REORDER_TO_FRONT
                putExtra(EXTRA_PULLED_BACK, true)
                putExtra(EXTRA_FROM_PACKAGE, fromPackage)
                putExtra(EXTRA_REMINDER_STEP, step)
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val title = when (step) {
            1 -> "Hey — still focusing"
            2 -> "Still away from focus"
            3 -> "Come back to Commit"
            4 -> "Focus is waiting"
            else -> "Last nudge — get back"
        }
        val body = "Away ${totalMinutes}m — tap to get back to focus."
        val notification = NotificationCompat.Builder(this, CHANNEL_NUDGE)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(
                NotificationCompat.BigTextStyle().bigText(
                    "Reminder $step/${REMINDER_GAPS_MIN.size}: you left your Commit session. " +
                        "Come back to 100Focus and keep focusing.",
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
        nm.notify(NOTIF_NUDGE_ID_BASE + step, notification)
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
                description =
                    "Fibonacci reminders when you open other apps during Commit"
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
        pendingHomePull?.let { handler.removeCallbacks(it) }
        pendingHomePull = null
        handler.removeCallbacks(tick)
        resetDistractionClock()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        val nm = getSystemService(NotificationManager::class.java)
        nm?.cancel(NOTIF_HOME_PULL_ID)
        for (i in 0..REMINDER_GAPS_MIN.size) {
            nm?.cancel(NOTIF_NUDGE_ID_BASE + i)
        }
        stopSelf()
    }

    companion object {
        private const val TAG = "FocusMonitor"
        const val ACTION_STOP = "com.hundredfocus.app.lock.STOP"
        const val EXTRA_PULLED_BACK = "pulled_back"
        const val EXTRA_FROM_PACKAGE = "from_package"
        const val EXTRA_REMINDER_STEP = "reminder_step"
        private const val CHANNEL_MONITOR = "focus_monitor"
        private const val CHANNEL_NUDGE = "focus_nudge_v2"
        private const val NOTIF_MONITOR_ID = 1001
        private const val NOTIF_NUDGE_ID_BASE = 1100
        private const val NOTIF_HOME_PULL_ID = 1099
        private const val POLL_MS = 700L
        private const val HOME_PULL_DELAY_MS = 250L
        private const val HOME_PULL_COOLDOWN_MS = 1200L

        /** Gaps between reminders: 5 → 3 → 2 → 1 → 1 minutes. */
        private val REMINDER_GAPS_MIN = intArrayOf(5, 3, 2, 1, 1)

        /** Cumulative away time (ms) when each reminder fires: 5 / 8 / 10 / 11 / 12 min. */
        private val REMINDER_CUMULATIVE_MS = longArrayOf(
            5 * 60_000L,
            8 * 60_000L,
            10 * 60_000L,
            11 * 60_000L,
            12 * 60_000L,
        )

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
