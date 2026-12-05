package com.hundredfocus.app.lock

import android.app.Activity
import android.app.AppOpsManager
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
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
 * Usage Access pull-back + dialer exemption + DND priority.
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
            "startShields" -> {
                startShields(ctx)
                result.success(true)
            }
            "stopShields" -> {
                stopShields(ctx)
                result.success(true)
            }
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
            "lockTaskActive" to false,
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

    private fun startShields(ctx: Context) {
        applyDndPriority(ctx, enable = true)
        FocusMonitorService.start(ctx)
    }

    private fun stopShields(ctx: Context) {
        FocusMonitorService.stop(ctx)
        applyDndPriority(ctx, enable = false)
    }

    private fun applyDndPriority(ctx: Context, enable: Boolean) {
        if (!hasDndAccess(ctx)) return
        val nm = ctx.getSystemService(NotificationManager::class.java) ?: return
        try {
            if (enable) {
                nm.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_PRIORITY)
            } else {
                nm.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_ALL)
            }
        } catch (_: SecurityException) {
            // Policy revoked mid-session.
        }
    }

    companion object {
        const val CHANNEL = "com.hundredfocus.app/android_lock"
    }
}
