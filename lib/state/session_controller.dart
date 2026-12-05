import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/session.dart';
import '../services/android_shields.dart';
import '../services/session_store.dart';

/// Shared session FSM. Countdown is wall-clock based and survives app restarts.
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
  /// Duolingo-style nag when the user leaves for another app.
  String? distractionNudge;

  Timer? _tick;
  Timer? _emergencyTick;
  DateTime? _emergencyWaitStarted;
  StreamSubscription<AndroidDistractionNudge>? _nudgeSub;

  Future<void> bootstrap() async {
    onboardingSeen = _store.hasSeenOnboarding;
    history = _store.loadHistory();
    await refreshShieldStatus();
    _listenForDistractionNudges();
    await _restoreActiveSession();
    notifyListeners();
  }

  void _listenForDistractionNudges() {
    _nudgeSub?.cancel();
    if (!AndroidShields.isAndroid) return;
    _nudgeSub = AndroidShields.distractionNudges().listen((nudge) {
      if (phase != SessionPhase.active &&
          phase != SessionPhase.emergencyConfirm &&
          phase != SessionPhase.emergencyWait &&
          phase != SessionPhase.emergencyPhrase) {
        return;
      }
      // Home pull-back is silent; ignore home events if any arrive.
      if (nudge.fromPackage == 'home') return;
      // Show the in-app reminder at most once until dismissed.
      if (distractionNudge != null) return;
      distractionNudge = 'STILL FOCUSING — your Commit is running.';
      notifyListeners();
    });
  }

  void clearDistractionNudge() {
    if (distractionNudge == null) return;
    distractionNudge = null;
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
  Future<void> startCommitSession() async {
    _cancelTimers();
    shieldWarning = null;
    await refreshShieldStatus();
    await _armShieldsIfPossible();

    active = FocusSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      plannedDuration: selectedDuration,
      startedAt: DateTime.now(),
    );
    remaining = selectedDuration;
    phase = SessionPhase.active;
    await _store.saveActiveSession(active!);
    _startTicker();
    notifyListeners();
  }

  Future<void> _restoreActiveSession() async {
    final saved = _store.loadActiveSession();
    if (saved == null) return;

    active = saved;
    selectedDuration = saved.plannedDuration;
    remaining = saved.remainingOf(saved.plannedDuration);

    if (remaining == Duration.zero) {
      // Time elapsed while the app was dead — complete as finished.
      await _finish(SessionOutcome.completed);
      return;
    }

    phase = SessionPhase.active;
    shieldWarning = null;
    await _armShieldsIfPossible();
    _startTicker();
  }

  Future<void> _armShieldsIfPossible() async {
    if (!AndroidShields.isAndroid) return;
    if (!shieldStatus.usageAccess) {
      shieldWarning =
          'Usage Access is off. Session will run without away reminders.';
      return;
    }
    // Ask for POST_NOTIFICATIONS so distraction nudges can heads-up.
    if (!shieldStatus.notificationsEnabled) {
      final granted = await AndroidShields.requestPostNotifications();
      await refreshShieldStatus();
      if (!granted && !shieldStatus.notificationsEnabled) {
        shieldWarning =
            'Notifications are off — distraction alerts will not show.';
      }
    }
    try {
      await AndroidShields.startShields();
    } catch (e) {
      shieldWarning = 'Shields failed to arm: $e';
    }
    if (shieldStatus.multiWindow) {
      shieldWarning = [
        ?shieldWarning,
        'Multi-window is active — away time still counts OS-wide.',
      ].join(' ');
    }
  }

  void _startTicker() {
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void _onTick() {
    final session = active;
    if (session == null || phase != SessionPhase.active) return;
    // Wall clock: remaining shrinks even if the app was closed.
    remaining = session.remainingOf(session.plannedDuration);
    if (remaining == Duration.zero) {
      unawaited(_finish(SessionOutcome.completed));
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
    distractionNudge = null;
    final session = active;
    if (session == null) return;
    session.endedAt = DateTime.now();
    session.outcome = outcome;
    phase = SessionPhase.complete;
    await _store.clearActiveSession();
    notifyListeners();
    await _store.saveSession(session);
    history = _store.loadHistory();
    notifyListeners();
  }

  Future<void> returnHome() async {
    _cancelTimers();
    await _disarmShields();
    await _store.clearActiveSession();
    active = null;
    remaining = Duration.zero;
    emergencyRemaining = Duration.zero;
    distractionNudge = null;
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
    _nudgeSub?.cancel();
    _nudgeSub = null;
    _cancelTimers();
    // Do not clear the persisted active session or disarm shields here —
    // process death / background should keep the Commit timer alive.
    super.dispose();
  }
}
