# 100Focus

Hard-commitment focus sessions for **iOS + Android** (fold-aware). Incoming phone calls can ring through (no in-app dialer); Messages/SMS stay silent; FaceTime and other chat are treated as distractions with other apps.

**Package name:** `com.hundredfocus.app`  
**Dart package:** `hundred_focus`  
**MVP milestone:** M3 — Android hybrid blockers (home pull-back + app reminders)

## Product promise (honest)

Third-party apps **cannot** true PIN-lock the OS. 100Focus ships the strongest practical lock plus friction UX:

- No primary “Give up” control
- Multi-step emergency exit (confirm → wait → type phrase)
- Broken sessions logged honestly
- Android: Usage Access — home/launcher pulls you back; other apps get Fibonacci reminders (5→3→2→1→1 min); dialer exempt

Known OS escape hatches remain: revoke Usage Access / special access, force-stop, uninstall, reboot, Safe Mode, OEM power menus, etc. See in-app shield setup + onboarding.

## Locked decisions

| Topic | Decision |
| --- | --- |
| Name | 100Focus |
| Stack | Flutter (iOS + Android, fold-aware) |
| Android hardness | Hybrid (Play-safer) — not Accessibility-primary, not Samsung-only |
| Calls | Allowed (dialer package exempt) |
| Messages / SMS | Silent (DND priority when policy access granted) |
| Home / launcher | Pull 100Focus back |
| Other apps / chat | Fibonacci reminders (tap to return) |

## Run locally

```bash
# Prerequisites: Flutter stable 3.50+, Xcode (iOS), Android SDK
flutter pub get

# iOS (macOS + Simulator or device)
flutter run -d ios

# Android (emulator, phone, or Fold)
flutter run -d android
```

On Android, open the shield icon on Home → grant **Usage Access** (required) and **Do Not Disturb access** (recommended) before Commit.

Useful checks:

```bash
flutter analyze
flutter test
```

## What’s shipped

### M1 — session skeleton
- Home with **100Focus** brand, duration picker, **Start Commit session**
- Active lock UI + multi-step emergency exit → **BROKEN**
- Session complete + local history
- Honest onboarding + fold-aware layout

### M3 — Android hybrid blockers
- MethodChannel `com.hundredfocus.app/android_lock`
- Foreground `FocusMonitorService` using Usage Access: **home → pull back**; **other apps → Fibonacci reminders** (5→3→2→1→1); dialer exempt
- Asks for notification permission; in-app **GET BACK TO FOCUS** banner on return
- Default dialer / phone stack exemption for incoming calls
- Optional DND priority filter (Messages quieter when policy access granted)
- Multi-window awareness (warn; shields stay OS-wide)
- In-app shield setup screen + escape-hatch copy
- Commit countdown persists across force-close / restart

## Architecture

```
lib/
  services/android_shields.dart   # Dart bridge
  screens/android_shield_setup_screen.dart
  state/session_controller.dart   # starts/stops shields at session edges
android/.../lock/
  FocusShieldPlugin.kt
  FocusMonitorService.kt
  ShieldAllowlist.kt
```

| Milestone | Focus |
| --- | --- |
| M1 | Session UX skeleton |
| M2 | iOS Family Controls shields |
| M3 (this) | Android hybrid blockers + Fold continuity |
| M4 | Store policy hardening |
| M5 | MVP freeze |

## Visual direction

8-bit / pixel-art monochrome (black / white / gray). Press Start 2P typography, chunky chrome, original schoolboy pixel hero matching the app icon (white bowl hair, gray fringe, chunky glasses — not third-party IP).

## License

Private / undecided until store listing prep.
