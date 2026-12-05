# M3 Android hybrid shields

Play-safer path (not Accessibility-primary, not Device Owner).

## Armed behavior
1. User grants **Usage Access**.
2. On **Start Commit**, `FocusMonitorService` runs as a foreground service.
3. Every ~900ms it reads recent UsageEvents. If the foreground package is outside the allowlist, it posts a high-priority **“Hey — still focusing”** heads-up (~2.2s), then launches `MainActivity` (so the alert can appear on top of the distraction app before pull-back).
4. Android 13+ **POST_NOTIFICATIONS** is requested from shield setup (**ALLOW**) and again when Commit starts. Nudge channel `focus_nudge_v2` is HIGH + bypass-DND so Priority filter does not swallow it.
5. Pull-back intents carry `pulled_back` / `from_package` extras; Flutter listens on EventChannel `com.hundredfocus.app/android_lock_events` and shows an in-app **GET BACK TO FOCUS** banner.
6. Allowlist always includes `com.hundredfocus.app` + default dialer (`ROLE_DIALER` / TelecomManager) + common phone/incall/system packages.
7. If **Notification policy access** is granted, interruption filter is set to **PRIORITY** for the session (helps quiet Message banners; calls still depend on user DND rules). Nudge channel bypasses DND.
8. On session end / emergency break → stop service, cancel nudge notif, restore interruption filter ALL.

## Escape hatches (document honestly)
- Revoke Usage Access or DND policy
- Force-stop / uninstall / Safe Mode / reboot
- Some OEM gesture escapes from pin
- Notification shade / quick settings on some devices

## Fold / multi-window
Shields are OS-wide (Usage Access), so split-screen still triggers pull-back. UI surfaces a multi-window warning when detected.
