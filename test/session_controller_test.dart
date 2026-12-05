import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hundred_focus/models/session.dart';
import 'package:hundred_focus/services/session_store.dart';
import 'package:hundred_focus/state/session_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SessionController controller;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final store = await SessionStore.open();
    controller = SessionController(store);
    await controller.bootstrap();
  });

  tearDown(() => controller.dispose());

  test('starts commit session and counts down phase', () async {
    controller.setDuration(const Duration(minutes: 25));
    await controller.startCommitSession();
    expect(controller.phase, SessionPhase.active);
    expect(controller.active, isNotNull);
    expect(controller.remaining, const Duration(minutes: 25));
  });

  test('emergency exit requires phrase and marks BROKEN', () async {
    await controller.startCommitSession();
    controller.beginEmergencyExit();
    expect(controller.phase, SessionPhase.emergencyConfirm);

    controller.confirmEmergencyIntent();
    expect(controller.phase, SessionPhase.emergencyWait);

    // Jump wait by finishing phrase path directly after forcing phase.
    controller.phase = SessionPhase.emergencyPhrase;
    final ok = await controller.submitEmergencyPhrase('wrong');
    expect(ok, isFalse);
    expect(controller.phase, SessionPhase.emergencyPhrase);

    final broken = await controller.submitEmergencyPhrase(
      SessionController.emergencyPhrase,
    );
    expect(broken, isTrue);
    expect(controller.phase, SessionPhase.complete);
    expect(controller.active?.outcome, SessionOutcome.broken);
    expect(controller.history, isNotEmpty);
  });

  test('cancel emergency returns to active', () async {
    await controller.startCommitSession();
    controller.beginEmergencyExit();
    controller.cancelEmergencyExit();
    expect(controller.phase, SessionPhase.active);
  });

  test('distraction nudge can be cleared', () async {
    await controller.startCommitSession();
    controller.distractionNudge = 'STILL FOCUSING — your Commit is running.';
    controller.notifyListeners();
    expect(controller.distractionNudge, isNotNull);
    controller.clearDistractionNudge();
    expect(controller.distractionNudge, isNull);
  });
}
