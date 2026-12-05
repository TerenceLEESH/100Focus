# M3 Android hybrid shields

Play-safer path (not Accessibility-primary, not Device Owner).

## Armed behavior
1. User grants **Usage Access** (+ notifications for other-app reminders).
2. On **Start Commit**, `FocusMonitorService` runs as a foreground service.
3. Every ~900ms it reads recent UsageEvents and branches:
   - **Home / launcher** (e.g. Samsung One UI) → **pull 100Focus back** via `AppTask.moveToFront` + `startActivity` (BAL-safe); full-screen notification fallback if OEM blocks both
   - **Other apps** (Instagram, Chrome, …) → Fibonacci **reminders** only (gaps **5 → 3 → 2 → 1 → 1** min at cumulative **5 / 8 / 10 / 11 / 12** min away); tap to return — no auto pull-back
   - **Dialer / phone / SystemUI / settings** → exempt / pause (incoming calls still work)
4. Away-app reminder clock pauses on allowlisted packages and **resets** when 100Focus is foreground again.
5. Android 13+ **POST_NOTIFICATIONS** is requested from shield setup (**ALLOW**) and on Commit start. Nudge channel `focus_nudge_v2` is HIGH + bypass-DND.
6. Home pull-back / reminder taps carry `pulled_back` extras; Flutter shows an in-app **GET BACK TO FOCUS** banner.
7. If **Notification policy access** is granted, interruption filter is **PRIORITY** for the session. Nudge channel bypasses DND.
8. On session end / emergency break → stop service, cancel nudge notifs, restore interruption filter ALL.

## Escape hatches (document honestly)
- Revoke Usage Access or DND policy
- Force-stop / uninstall / Safe Mode / reboot
- Some OEM gesture escapes from pin
- Notification shade / quick settings on some devices
- Ignoring other-app reminders (no forced pull-back from those apps)

## Fold / multi-window
Shields are OS-wide (Usage Access). Split-screen home still pulls back; other-app panes still accumulate reminder time.
