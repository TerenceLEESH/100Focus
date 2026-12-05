import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/session.dart';
import '../services/android_shields.dart';
import '../services/session_store.dart';

/// Shared session FSM. M3 Android hybrid shields start/stop at session edges.
class SessionController extends ChangeNotifier {
  SessionController(this._store);

  static const emergencyPhrase = 'I AM ENDING FOCUS EARLY';
  static const emergencyWait = Duration(seconds: 30);

  final SessionStore _store;

  SessionPhase phase = SessionPhase.idle;
  FocusSession? active;
  Duration selectedDuration = const Duration(minutes: 25);
  Duration remaining = Duration.zero;
  Duration emergencyRemaining = Duration.zero;
  List<FocusSession> history = [];
  bool onboardingSeen = false;
  AndroidShieldStatus shieldStatus = AndroidShieldStatus.unsupported;
  String? shieldWarning;

  Timer? _tick;
  Timer? _emergencyTick;
  DateTime? _emergencyWaitStarted;

  Future<void> bootstrap() async {
    onboardingSeen = _store.hasSeenOnboarding;
    history = _store.loadHistory();
    await refreshShieldStatus();
    notifyListeners();
  }

  Future<void> refreshShieldStatus() async {
    shieldStatus = await AndroidShields.getStatus();
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    await _store.markOnboardingSeen();
    onboardingSeen = true;
    notifyListeners();
  }

  void setDuration(Duration duration) {
    if (phase != SessionPhase.idle && phase != SessionPhase.complete) return;
    selectedDuration = duration;
    notifyListeners();
  }

  /// Starts Commit mode. On Android, arms hybrid shields when Usage Access is on.
  Future<void> startCommitSession({bool preferLockTask = false}) async {
    _cancelTimers();
    shieldWarning = null;
    await refreshShieldStatus();

    if (AndroidShields.isAndroid) {
      if (!shieldStatus.usageAccess) {
        shieldWarning =
            'Usage Access is off. Session will run without pull-back shields.';
      } else {
        try {
          await AndroidShields.startShields();
          if (preferLockTask) {
            await AndroidShields.startLockTask();
          }
        } catch (e) {
          shieldWarning = 'Shields failed to arm: $e';
        }
      }
      if (shieldStatus.multiWindow) {
        shieldWarning = [
          ?shieldWarning,
          'Multi-window is active — pull-back still applies OS-wide.',
        ].join(' ');
      }
    }

    active = FocusSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      plannedDuration: selectedDuration,
      startedAt: DateTime.now(),
    );
    remaining = selectedDuration;
    phase = SessionPhase.active;
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
    notifyListeners();
  }

  void _onTick() {
    final session = active;
    if (session == null || phase != SessionPhase.active) return;
    remaining = session.remainingOf(session.plannedDuration);
    if (remaining == Duration.zero) {
      _finish(SessionOutcome.completed);
      return;
    }
    notifyListeners();
  }

  void beginEmergencyExit() {
    if (phase != SessionPhase.active) return;
    phase = SessionPhase.emergencyConfirm;
    notifyListeners();
  }

  void cancelEmergencyExit() {
    if (phase == SessionPhase.emergencyConfirm ||
        phase == SessionPhase.emergencyWait ||
        phase == SessionPhase.emergencyPhrase) {
      _emergencyTick?.cancel();
      _emergencyTick = null;
      _emergencyWaitStarted = null;
      emergencyRemaining = Duration.zero;
      phase = SessionPhase.active;
      notifyListeners();
    }
  }

  void confirmEmergencyIntent() {
    if (phase != SessionPhase.emergencyConfirm) return;
    phase = SessionPhase.emergencyWait;
    _emergencyWaitStarted = DateTime.now();
    emergencyRemaining = emergencyWait;
    _emergencyTick?.cancel();
    _emergencyTick =
        Timer.periodic(const Duration(seconds: 1), (_) => _onEmergencyTick());
    notifyListeners();
  }

  void _onEmergencyTick() {
    final started = _emergencyWaitStarted;
    if (started == null || phase != SessionPhase.emergencyWait) return;
    final elapsed = DateTime.now().difference(started);
    final left = emergencyWait - elapsed;
    if (left <= Duration.zero) {
      emergencyRemaining = Duration.zero;
      _emergencyTick?.cancel();
      phase = SessionPhase.emergencyPhrase;
    } else {
      emergencyRemaining = left;
    }
    notifyListeners();
  }

  Future<bool> submitEmergencyPhrase(String input) async {
    if (phase != SessionPhase.emergencyPhrase) return false;
    if (input.trim().toUpperCase() != emergencyPhrase) return false;
    await _finish(SessionOutcome.broken);
    return true;
  }

  Future<void> _finish(SessionOutcome outcome) async {
    _cancelTimers();
    await _disarmShields();
    final session = active;
    if (session == null) return;
    session.endedAt = DateTime.now();
    session.outcome = outcome;
    phase = SessionPhase.complete;
    notifyListeners();
    await _store.saveSession(session);
    history = _store.loadHistory();
    notifyListeners();
  }

  Future<void> returnHome() async {
    _cancelTimers();
    await _disarmShields();
    active = null;
    remaining = Duration.zero;
    emergencyRemaining = Duration.zero;
    phase = SessionPhase.idle;
    notifyListeners();
  }

  Future<void> _disarmShields() async {
    if (!AndroidShields.isAndroid) return;
    try {
      await AndroidShields.stopShields();
    } catch (_) {
      // Best-effort disarm.
    }
  }

  void _cancelTimers() {
    _tick?.cancel();
    _tick = null;
    _emergencyTick?.cancel();
    _emergencyTick = null;
    _emergencyWaitStarted = null;
  }

  @override
  void dispose() {
    _cancelTimers();
    // Fire-and-forget; dispose can't be async.
    unawaited(_disarmShields());
    super.dispose();
  }
}
