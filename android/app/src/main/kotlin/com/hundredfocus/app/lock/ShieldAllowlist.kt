package com.hundredfocus.app.lock

import android.content.Context
import android.content.pm.PackageManager
import android.telecom.TelecomManager

/**
 * Packages allowed to stay in the foreground during a Commit session.
 * Default dialer / phone stack is exempt so incoming calls can ring through.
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

        // Always allow system UI / permission controllers so settings aren't bricked mid-grant.
        allowed.addAll(
            listOf(
                "com.android.systemui",
                "com.android.settings",
                "com.google.android.permissioncontroller",
                "com.android.permissioncontroller",
                "com.google.android.packageinstaller",
                "com.android.packageinstaller",
                "com.google.android.apps.wellbeing",
                "com.samsung.android.forest", // Digital Wellbeing on some Samsung builds
            ),
        )

        return allowed.filter { packageExists(context, it) }.toSet()
    }

    fun resolveDialerPackage(context: Context): String? {
        return try {
            context.getSystemService(TelecomManager::class.java)?.defaultDialerPackage
        } catch (_: Exception) {
            null
        }
    }

    private fun packageExists(context: Context, pkg: String): Boolean {
        return try {
            context.packageManager.getPackageInfo(pkg, 0)
            true
        } catch (_: PackageManager.NameNotFoundException) {
            false
        }
    }
}
