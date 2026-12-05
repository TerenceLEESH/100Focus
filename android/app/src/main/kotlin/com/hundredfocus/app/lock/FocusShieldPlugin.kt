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
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Hybrid (Play-safer) shield bridge for M3.
 * Usage Access pull-back + dialer exemption + DND priority + distraction nudges.
 */
class FocusShieldPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware,
    EventChannel.StreamHandler {
    private lateinit var channel: MethodChannel
    private lateinit var events: EventChannel
    private var appContext: Context? = null
    private var activity: Activity? = null
    private var eventSink: EventChannel.EventSink? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        appContext = binding.applicationContext
        instance = this
        channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(this)
        events = EventChannel(binding.binaryMessenger, EVENTS)
        events.setStreamHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        events.setStreamHandler(null)
        eventSink = null
        if (instance === this) instance = null
        appContext = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        binding.addOnNewIntentListener { intent ->
            handlePullBackIntent(intent)
            false
        }
        handlePullBackIntent(binding.activity.intent)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
        binding.addOnNewIntentListener { intent ->
            handlePullBackIntent(intent)
            false
        }
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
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

    private fun handlePullBackIntent(intent: Intent?) {
        if (intent?.getBooleanExtra(FocusMonitorService.EXTRA_PULLED_BACK, false) != true) {
            return
        }
        val from = intent.getStringExtra(FocusMonitorService.EXTRA_FROM_PACKAGE) ?: "another app"
        emitPulledBack(from)
        // Consume so rotation doesn't re-fire.
        intent.removeExtra(FocusMonitorService.EXTRA_PULLED_BACK)
        intent.removeExtra(FocusMonitorService.EXTRA_FROM_PACKAGE)
    }

    private fun emitPulledBack(fromPackage: String) {
        val payload = mapOf(
            "type" to "pulled_back",
            "fromPackage" to fromPackage,
            "message" to "Hey — get back to focus. Distracted by $fromPackage.",
        )
        // EventChannel must be used on platform thread; we're already on main.
        activity?.runOnUiThread {
            eventSink?.success(payload)
        } ?: eventSink?.success(payload)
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
        const val EVENTS = "com.hundredfocus.app/android_lock_events"

        @Volatile
        private var instance: FocusShieldPlugin? = null

        fun emitPulledBack(fromPackage: String) {
            instance?.emitPulledBack(fromPackage)
        }
    }
}
