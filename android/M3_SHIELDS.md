# M3 Android hybrid shields

Play-safer path (not Accessibility-primary, not Device Owner).

## Armed behavior
1. User grants **Usage Access**.
2. On **Start Commit**, `FocusMonitorService` runs as a foreground service.
3. Every ~900ms it reads recent UsageEvents. If the foreground package is outside the allowlist, it launches `MainActivity` to the front.
4. Allowlist always includes `com.hundredfocus.app` + default dialer (`ROLE_DIALER` / TelecomManager) + common phone/incall/system packages.
5. If **Notification policy access** is granted, interruption filter is set to **PRIORITY** for the session (helps quiet Message banners; calls still depend on user DND rules).
6. On session end / emergency break / dispose → stop service and restore interruption filter ALL.

## Optional helpers
- Digital Wellbeing / Focus Mode settings deeplink
- `startLockTask` / `stopLockTask` for user-initiated screen pinning

## Escape hatches (document honestly)
- Revoke Usage Access or DND policy
- Force-stop / uninstall / Safe Mode / reboot
- Some OEM gesture escapes from pin
- Notification shade / quick settings on some devices

## Fold / multi-window
Shields are OS-wide (Usage Access), so split-screen still triggers pull-back. UI surfaces a multi-window warning when detected.
