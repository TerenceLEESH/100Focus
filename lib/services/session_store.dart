import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/session.dart';

/// Local-only persistence for history, onboarding, and an in-flight Commit session.
class SessionStore {
  SessionStore(this._prefs);

  static const _historyKey = 'session_history_v1';
  static const _onboardingKey = 'onboarding_seen_v1';
  static const _activeKey = 'active_session_v1';

  final SharedPreferences _prefs;

  static Future<SessionStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    return SessionStore(prefs);
  }

  bool get hasSeenOnboarding => _prefs.getBool(_onboardingKey) ?? false;

  Future<void> markOnboardingSeen() => _prefs.setBool(_onboardingKey, true);

  List<FocusSession> loadHistory() {
    final raw = _prefs.getString(_historyKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => FocusSession.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  }

  Future<void> saveSession(FocusSession session) async {
    final history = loadHistory();
    final idx = history.indexWhere((s) => s.id == session.id);
    if (idx >= 0) {
      history[idx] = session;
    } else {
      history.insert(0, session);
    }
    final encoded = jsonEncode(history.map((s) => s.toJson()).toList());
    await _prefs.setString(_historyKey, encoded);
  }

  /// Persists the running Commit session so the countdown survives process death.
  Future<void> saveActiveSession(FocusSession session) async {
    await _prefs.setString(
      _activeKey,
      jsonEncode({
        'session': session.toJson(),
        'savedAt': DateTime.now().toIso8601String(),
      }),
    );
  }

  FocusSession? loadActiveSession() {
    final raw = _prefs.getString(_activeKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final sessionJson = map['session'] as Map<String, dynamic>;
      final session = FocusSession.fromJson(sessionJson);
      // Only restore unfinished sessions.
      if (session.endedAt != null || session.outcome != null) return null;
      return session;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearActiveSession() => _prefs.remove(_activeKey);
}
