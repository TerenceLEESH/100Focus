import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_focus/services/android_shields.dart';

void main() {
  test('AndroidShieldStatus parses status map', () {
    final status = AndroidShieldStatus.fromMap({
      'shieldsSupported': true,
      'usageAccess': true,
      'notificationPolicyAccess': false,
      'dialerPackage': 'com.android.dialer',
      'multiWindow': true,
      'lockTaskActive': false,
    });
    expect(status.supported, isTrue);
    expect(status.readyForCommit, isTrue);
    expect(status.dialerPackage, 'com.android.dialer');
    expect(status.multiWindow, isTrue);
    expect(status.notificationPolicyAccess, isFalse);
  });

  test('unsupported status is not ready', () {
    expect(AndroidShieldStatus.unsupported.readyForCommit, isFalse);
  });
}
