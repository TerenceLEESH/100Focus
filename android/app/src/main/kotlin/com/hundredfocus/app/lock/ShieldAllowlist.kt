package com.hundredfocus.app.lock

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.telecom.TelecomManager

/**
 * Packages allowed to stay in the foreground during a Commit session.
 * Default dialer / phone stack is exempt so incoming calls can ring through.
 * Home launchers are NOT allowlisted — they trigger an immediate pull-back.
 */
object ShieldAllowlist {
    fun allowedPackages(context: Context): Set<String> {
        val allowed = linkedSetOf(context.packageName)

        // Default dialer (ROLE_DIALER or TelecomManager fallback).
        resolveDialerPackage(context)?.let { allowed.add(it) }

        // Common AOSP / OEM phone + telecom packages (incoming-call UX).
        allowed.addAll(
            listOf(
                "com.android.phone",
                "com.android.server.telecom",
                "com.android.dialer",
                "com.google.android.dialer",
                "com.samsung.android.dialer",
                "com.samsung.android.incallui",
                "com.android.incallui",
                "com.google.android.apps.googlevoice",
            ),
        )

        // System UI / permission controllers so settings aren't bricked mid-grant.
        // Home launchers intentionally excluded (see [isHomeLauncher]).
        allowed.addAll(
            listOf(
                "com.android.systemui",
                "com.android.settings",
                "com.google.android.permissioncontroller",
                "com.android.permissioncontroller",
                "com.google.android.packageinstaller",
                "com.android.packageinstaller",
                "com.google.android.apps.wellbeing",
                "com.samsung.android.forest",
            ),
        )

        return allowed.filter { packageExists(context, it) }.toSet()
    }

    /**
     * True if [pkg] is a home/launcher screen (One UI, Pixel, etc.).
     * Leaving Commit for home should pull 100Focus back immediately.
     */
    fun isHomeLauncher(context: Context, pkg: String): Boolean {
        if (pkg == context.packageName) return false
        // Fast path: known OEM launchers (works even when package visibility hides resolve).
        if (pkg in KNOWN_LAUNCHERS || looksLikeLauncherPackage(pkg)) return true

        return try {
            val pm = context.packageManager
            val homeIntent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
            val defaultHome = pm.resolveActivity(
                homeIntent,
                PackageManager.MATCH_DEFAULT_ONLY,
            )?.activityInfo?.packageName
            if (defaultHome != null && defaultHome == pkg) return true

            @Suppress("DEPRECATION")
            val homes = pm.queryIntentActivities(homeIntent, PackageManager.MATCH_DEFAULT_ONLY)
            homes.any { it.activityInfo.packageName == pkg }
        } catch (_: Exception) {
            false
        }
    }

    fun resolveDialerPackage(context: Context): String? {
        return try {
            context.getSystemService(TelecomManager::class.java)?.defaultDialerPackage
        } catch (_: Exception) {
            null
        }
    }

    private fun looksLikeLauncherPackage(pkg: String): Boolean {
        val lower = pkg.lowercase()
        return lower.endsWith(".launcher") ||
            lower.endsWith(".launcher2") ||
            lower.endsWith(".launcher3") ||
            lower.contains(".launcher.") ||
            (lower.endsWith(".home") && lower.contains("miui"))
    }

    private fun packageExists(context: Context, pkg: String): Boolean {
        return try {
            context.packageManager.getPackageInfo(pkg, 0)
            true
        } catch (_: PackageManager.NameNotFoundException) {
            false
        }
    }

    private val KNOWN_LAUNCHERS = setOf(
        "com.sec.android.app.launcher", // Samsung One UI Home
        "com.sec.android.app.twlauncher",
        "com.samsung.android.app.launcher",
        "com.samsung.android.launcher",
        "com.google.android.apps.nexuslauncher",
        "com.android.launcher",
        "com.android.launcher3",
        "com.android.launcher2",
        "com.miui.home",
        "com.huawei.android.launcher",
        "com.oppo.launcher",
        "com.bbk.launcher2",
        "com.vivo.launcher",
        "com.oneplus.launcher",
        "net.oneplus.launcher",
        "com.motorola.launcher3",
        "com.sonyericsson.home",
        "com.asus.launcher",
        "com.teslacoilsw.launcher",
        "com.microsoft.launcher",
        "com.actionlauncher.playstore",
        "com.realme.launcher",
        "com.transsion.hilauncher",
    )
}
