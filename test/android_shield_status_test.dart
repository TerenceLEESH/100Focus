import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_focus/services/android_shields.dart';

void main() {
  test('AndroidShieldStatus parses status map', () {
    final status = AndroidShieldStatus.fromMap({
      'shieldsSupported': true,
      'usageAccess': true,
      'notificationPolicyAccess': false,
      'notificationsEnabled': true,
      'dialerPackage': 'com.android.dialer',
      'multiWindow': true,
      'lockTaskActive': false,
    });
    expect(status.supported, isTrue);
    expect(status.readyForCommit, isTrue);
    expect(status.dialerPackage, 'com.android.dialer');
    expect(status.multiWindow, isTrue);
    expect(status.notificationPolicyAccess, isFalse);
    expect(status.notificationsEnabled, isTrue);
  });

  test('unsupported status is not ready', () {
    expect(AndroidShieldStatus.unsupported.readyForCommit, isFalse);
  });

  test('AndroidDistractionNudge holds package + message', () {
    const nudge = AndroidDistractionNudge(
      fromPackage: 'com.instagram.android',
      message: 'Hey — get back to focus.',
    );
    expect(nudge.fromPackage, 'com.instagram.android');
    expect(nudge.message, contains('focus'));
  });
}
