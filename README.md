# 100Focus

Hard-commitment focus sessions for **iOS + Android** (fold-aware). Incoming phone calls can ring through (no in-app dialer); Messages/SMS stay silent; FaceTime and other chat are treated as distractions with other apps.

**Package name:** `com.hundredfocus.app`  
**Dart package:** `hundred_focus`  
**MVP milestone:** M1 — session skeleton only (no real OS shields yet)

## Product promise (honest)

Third-party apps **cannot** true PIN-lock the OS. 100Focus ships the strongest practical lock plus friction UX:

- No primary “Give up” control
- Multi-step emergency exit (confirm → wait → type phrase)
- Broken sessions logged honestly

Known OS escape hatches remain: revoke Screen Time / special access, force-stop, uninstall, reboot, Safe Mode, etc. See in-app onboarding.

## Locked decisions

| Topic | Decision |
| --- | --- |
| Name | 100Focus |
| Stack | Flutter (iOS + Android, fold-aware) |
| Android hardness | Hybrid (Play-safer) — not Accessibility-primary, not Samsung-only |
| Calls | Allowed |
| Messages / SMS | Silent (no banners) during session |
| FaceTime / other chat | Blocked with distraction apps |

## Run locally

```bash
# Prerequisites: Flutter stable 3.50+, Xcode (iOS), Android SDK
flutter pub get

# iOS (macOS + Simulator or device)
flutter run -d ios

# Android (emulator, phone, or Fold)
flutter run -d android
```

Useful checks:

```bash
flutter analyze
flutter test
```

## What’s in this skeleton (M1)

- Home with **100Focus** brand, duration picker (25 / 45 / 90 / custom), **Start Commit session**
- Active lock UI: countdown, calm empty state, incoming-calls note (no dialer button), no primary Give Up
- Emergency exit: confirm → 30s wait → type `I AM ENDING FOCUS EARLY` → session **BROKEN**
- Session complete screen + local history (`shared_preferences`)
- Honest onboarding copy about OS limits
- Fold-aware layout basics (responsive / large-width breathing room)

## Architecture (future native shields)

```
lib/                     # Flutter UI + session FSM
  models/                # FocusSession, phases, outcomes
  state/                 # SessionController (timer + emergency friction)
  services/              # SessionStore (local history)
  screens/               # Onboarding, home, active, emergency, complete, history
  theme/                 # Visual direction (ink + mint)

# Planned native modules (not in M1)
ios/                     # + Screen Time extensions (FamilyControls / ManagedSettings / DeviceActivity)
android/                 # + Usage Access / Wellbeing hybrid / dialer exemption / optional Lock Task
```

Bridge plan: MethodChannel / Pigeon between `SessionController` and platform lock modules. Session state machine stays in Dart; shields start/stop at session boundaries.

| Milestone | Focus |
| --- | --- |
| M1 (this PR) | Session UX skeleton |
| M2 | iOS Family Controls shields |
| M3 | Android hybrid blockers + Fold continuity |
| M4 | Store policy hardening |
| M5 | MVP freeze |

## Visual direction

8-bit / pixel-art monochrome (black / white / gray). Press Start 2P typography, chunky chrome, original Nobita-inspired schoolboy pixel hero (round face, glasses, short hair — not Fujiko/Doraemon IP). Motions: character idle bounce/walk, timer pulse/blink, button press squash.

## License

Private / undecided until store listing prep.
