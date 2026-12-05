package com.hundredfocus.app.lock

import android.app.Activity
import android.app.AppOpsManager
import android.app.NotificationManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Hybrid (Play-safer) shield bridge for M3.
 * Usage Access pull-back + dialer exemption + DND priority + Wellbeing helper + optional Lock Task.
 */
class FocusShieldPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {
    private lateinit var channel: MethodChannel
    private var appContext: Context? = null
    private var activity: Activity? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        appContext = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        appContext = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val ctx = appContext
        if (ctx == null) {
            result.error("no_context", "Plugin not attached", null)
            return
        }
        when (call.method) {
            "getStatus" -> result.success(statusMap(ctx))
            "openUsageAccessSettings" -> {
                openUsageAccess(ctx)
                result.success(true)
            }
            "openNotificationPolicySettings" -> {
                openDndAccess(ctx)
                result.success(true)
            }
            "openWellbeingFocusMode" -> result.success(openWellbeing(ctx))
            "openAppSettings" -> {
                openAppDetails(ctx)
                result.success(true)
            }
            "startShields" -> {
                startShields(ctx)
                result.success(true)
            }
            "stopShields" -> {
                stopShields(ctx)
                result.success(true)
            }
            "startLockTask" -> result.success(startLockTask())
            "stopLockTask" -> result.success(stopLockTask())
            "getDialerPackage" -> result.success(ShieldAllowlist.resolveDialerPackage(ctx))
            else -> result.notImplemented()
        }
    }

    private fun statusMap(ctx: Context): Map<String, Any?> {
        val act = activity
        return mapOf(
            "platform" to "android",
            "usageAccess" to hasUsageAccess(ctx),
            "notificationPolicyAccess" to hasDndAccess(ctx),
            "dialerPackage" to ShieldAllowlist.resolveDialerPackage(ctx),
            "multiWindow" to (act?.isInMultiWindowMode == true),
            "lockTaskActive" to (act?.isInLockTaskMode() == true),
            "shieldsSupported" to true,
        )
    }

    private fun hasUsageAccess(ctx: Context): Boolean {
        val appOps = ctx.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                ctx.packageName,
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                ctx.packageName,
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun hasDndAccess(ctx: Context): Boolean {
        val nm = ctx.getSystemService(NotificationManager::class.java) ?: return false
        return nm.isNotificationPolicyAccessGranted
    }

    private fun openUsageAccess(ctx: Context) {
        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        ctx.startActivity(intent)
    }

    private fun openDndAccess(ctx: Context) {
        val intent = Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        ctx.startActivity(intent)
    }

    private fun openAppDetails(ctx: Context) {
        val intent = Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.fromParts("package", ctx.packageName, null),
        ).apply { addFlags(Intent.FLAG_ACTIVITY_NEW_TASK) }
        ctx.startActivity(intent)
    }

    private fun openWellbeing(ctx: Context): Boolean {
        val candidates = listOf(
            Intent().setComponent(
                ComponentName(
                    "com.google.android.apps.wellbeing",
                    "com.google.android.apps.wellbeing.settings.TopLevelSettingsActivity",
                ),
            ),
            Intent(Intent.ACTION_MAIN).setPackage("com.google.android.apps.wellbeing"),
            Intent(Settings.ACTION_SETTINGS),
        )
        for (base in candidates) {
            try {
                val intent = Intent(base).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                ctx.startActivity(intent)
                return true
            } catch (_: Exception) {
                // try next
            }
        }
        return false
    }

    private fun startShields(ctx: Context) {
        applyDndPriority(ctx, enable = true)
        FocusMonitorService.start(ctx)
    }

    private fun stopShields(ctx: Context) {
        FocusMonitorService.stop(ctx)
        applyDndPriority(ctx, enable = false)
        stopLockTask()
    }

    private fun applyDndPriority(ctx: Context, enable: Boolean) {
        if (!hasDndAccess(ctx)) return
        val nm = ctx.getSystemService(NotificationManager::class.java) ?: return
        try {
            if (enable) {
                // Priority / calls-capable filter: suppress noisy banners; calls can still alert
                // depending on user DND config. Better than full silence for our calls-OK policy.
                nm.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_PRIORITY)
            } else {
                nm.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_ALL)
            }
        } catch (_: SecurityException) {
            // Policy revoked mid-session.
        }
    }

    private fun startLockTask(): Boolean {
        val act = activity ?: return false
        return try {
            act.startLockTask()
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun stopLockTask(): Boolean {
        val act = activity ?: return false
        return try {
            if (act.isInLockTaskMode()) {
                act.stopLockTask()
            }
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun Activity.isInLockTaskMode(): Boolean {
        val am = getSystemService(Context.ACTIVITY_SERVICE) as android.app.ActivityManager
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            am.lockTaskModeState != android.app.ActivityManager.LOCK_TASK_MODE_NONE
        } else {
            @Suppress("DEPRECATION")
            am.isInLockTaskMode
        }
    }

    companion object {
        const val CHANNEL = "com.hundredfocus.app/android_lock"
    }
}
