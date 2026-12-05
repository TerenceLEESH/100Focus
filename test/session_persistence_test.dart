import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hundred_focus/models/session.dart';
import 'package:hundred_focus/services/session_store.dart';
import 'package:hundred_focus/state/session_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('active countdown survives controller restart via wall clock', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await SessionStore.open();

    final first = SessionController(store);
    await first.bootstrap();
    first.setDuration(const Duration(minutes: 10));
    await first.startCommitSession();
    expect(first.phase, SessionPhase.active);
    final startedAt = first.active!.startedAt;
    first.dispose();

    // Simulate time passing while the app was closed.
    final resumedStore = await SessionStore.open();
    // Overwrite startedAt to 3 minutes ago by rewriting prefs.
    final saved = resumedStore.loadActiveSession()!;
    final backdated = FocusSession(
      id: saved.id,
      plannedDuration: saved.plannedDuration,
      startedAt: startedAt.subtract(const Duration(minutes: 3)),
    );
    await resumedStore.saveActiveSession(backdated);

    final second = SessionController(resumedStore);
    await second.bootstrap();
    expect(second.phase, SessionPhase.active);
    expect(second.active, isNotNull);
    // ~7 minutes left after 3 minutes elapsed.
    expect(second.remaining.inSeconds, closeTo(7 * 60, 5));
    second.dispose();
  });

  test('expired active session completes on restore', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await SessionStore.open();
    final expired = FocusSession(
      id: 'expired',
      plannedDuration: const Duration(minutes: 1),
      startedAt: DateTime.now().subtract(const Duration(minutes: 5)),
    );
    await store.saveActiveSession(expired);

    final controller = SessionController(store);
    await controller.bootstrap();
    expect(controller.phase, SessionPhase.complete);
    expect(controller.active?.outcome, SessionOutcome.completed);
    expect(store.loadActiveSession(), isNull);
    controller.dispose();
  });
}
