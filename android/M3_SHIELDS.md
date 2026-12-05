# M3 Android hybrid shields

Play-safer path (not Accessibility-primary, not Device Owner).

## Armed behavior
1. User grants **Usage Access** (+ notifications for reminders).
2. On **Start Commit**, `FocusMonitorService` runs as a foreground service.
3. Every ~900ms it reads recent UsageEvents. Time spent in non-allowlisted apps accumulates (paused on dialer/SystemUI/settings; reset when 100Focus is foreground again).
4. Fibonacci **away reminders** (gaps **5 → 3 → 2 → 1 → 1** minutes) fire at cumulative away times **5 / 8 / 10 / 11 / 12** minutes. No instant auto pull-back — tap the notification to return.
5. Android 13+ **POST_NOTIFICATIONS** is requested from shield setup (**ALLOW**) and again when Commit starts. Nudge channel `focus_nudge_v2` is HIGH + bypass-DND.
6. Reminder taps carry `pulled_back` / `from_package` extras; Flutter listens on EventChannel `com.hundredfocus.app/android_lock_events` and shows an in-app **GET BACK TO FOCUS** banner.
7. Allowlist always includes `com.hundredfocus.app` + default dialer (`ROLE_DIALER` / TelecomManager) + common phone/incall/system packages.
8. If **Notification policy access** is granted, interruption filter is set to **PRIORITY** for the session. Nudge channel bypasses DND.
9. On session end / emergency break → stop service, cancel nudge notifs, restore interruption filter ALL.

## Escape hatches (document honestly)
- Revoke Usage Access or DND policy
- Force-stop / uninstall / Safe Mode / reboot
- Some OEM gesture escapes from pin
- Notification shade / quick settings on some devices
- Ignoring reminders (no forced pull-back)

## Fold / multi-window
Shields are OS-wide (Usage Access), so split-screen distraction time still accumulates. UI surfaces a multi-window warning when detected.
