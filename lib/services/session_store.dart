import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/session.dart';

/// Local-only persistence for session history and onboarding flag.
class SessionStore {
  SessionStore(this._prefs);

  static const _historyKey = 'session_history_v1';
  static const _onboardingKey = 'onboarding_seen_v1';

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
}
