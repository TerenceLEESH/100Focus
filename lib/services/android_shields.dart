import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Dart face of M3 hybrid Android shields (Usage Access away reminders + dialer
/// exemption + DND priority + Fibonacci distraction nudges).
class AndroidShields {
  AndroidShields._();

  static const _channel = MethodChannel('com.hundredfocus.app/android_lock');
  static const _events = EventChannel('com.hundredfocus.app/android_lock_events');

  static bool get isAndroid => !kIsWeb && Platform.isAndroid;

  /// Stream of distraction pull-back nudges from the Android monitor.
  static Stream<AndroidDistractionNudge> distractionNudges() {
    if (!isAndroid) return const Stream.empty();
    return _events.receiveBroadcastStream().map((raw) {
      final map = Map<String, Object?>.from(raw as Map);
      return AndroidDistractionNudge(
        fromPackage: map['fromPackage'] as String? ?? 'another app',
        message: map['message'] as String? ??
            'Hey — get back to focus.',
      );
    });
  }

  static Future<AndroidShieldStatus> getStatus() async {
    if (!isAndroid) return AndroidShieldStatus.unsupported;
    try {
      final raw = await _channel.invokeMapMethod<String, Object?>('getStatus');
      if (raw == null) return AndroidShieldStatus.unsupported;
      return AndroidShieldStatus.fromMap(raw);
    } on PlatformException {
      return AndroidShieldStatus.unsupported;
    }
  }

  static Future<void> openUsageAccessSettings() async {
    if (!isAndroid) return;
    await _channel.invokeMethod<void>('openUsageAccessSettings');
  }

  static Future<void> openNotificationPolicySettings() async {
    if (!isAndroid) return;
    await _channel.invokeMethod<void>('openNotificationPolicySettings');
  }

  static Future<void> openAppNotificationSettings() async {
    if (!isAndroid) return;
    await _channel.invokeMethod<void>('openAppNotificationSettings');
  }

  /// Shows the Android 13+ POST_NOTIFICATIONS system dialog when needed.
  /// Returns whether notifications are enabled afterward.
  static Future<bool> requestPostNotifications() async {
    if (!isAndroid) return true;
    try {
      final ok = await _channel.invokeMethod<bool>('requestPostNotifications');
      return ok ?? false;
    } on PlatformException {
      return false;
    }
  }

  static Future<void> startShields() async {
    if (!isAndroid) return;
    await _channel.invokeMethod<void>('startShields');
  }

  static Future<void> stopShields() async {
    if (!isAndroid) return;
    await _channel.invokeMethod<void>('stopShields');
  }
}

class AndroidDistractionNudge {
  const AndroidDistractionNudge({
    required this.fromPackage,
    required this.message,
  });

  final String fromPackage;
  final String message;
}

class AndroidShieldStatus {
  const AndroidShieldStatus({
    required this.supported,
    required this.usageAccess,
    required this.notificationPolicyAccess,
    required this.notificationsEnabled,
    required this.dialerPackage,
    required this.multiWindow,
    required this.lockTaskActive,
  });

  final bool supported;
  final bool usageAccess;
  final bool notificationPolicyAccess;
  final bool notificationsEnabled;
  final String? dialerPackage;
  final bool multiWindow;
  final bool lockTaskActive;

  static const unsupported = AndroidShieldStatus(
    supported: false,
    usageAccess: false,
    notificationPolicyAccess: false,
    notificationsEnabled: false,
    dialerPackage: null,
    multiWindow: false,
    lockTaskActive: false,
  );

  factory AndroidShieldStatus.fromMap(Map<String, Object?> map) {
    return AndroidShieldStatus(
      supported: map['shieldsSupported'] == true,
      usageAccess: map['usageAccess'] == true,
      notificationPolicyAccess: map['notificationPolicyAccess'] == true,
      notificationsEnabled: map['notificationsEnabled'] == true,
      dialerPackage: map['dialerPackage'] as String?,
      multiWindow: map['multiWindow'] == true,
      lockTaskActive: map['lockTaskActive'] == true,
    );
  }

  bool get readyForCommit => supported && usageAccess;

  AndroidShieldStatus copyWith({
    bool? usageAccess,
    bool? notificationPolicyAccess,
    bool? notificationsEnabled,
    String? dialerPackage,
    bool? multiWindow,
    bool? lockTaskActive,
  }) {
    return AndroidShieldStatus(
      supported: supported,
      usageAccess: usageAccess ?? this.usageAccess,
      notificationPolicyAccess:
          notificationPolicyAccess ?? this.notificationPolicyAccess,
      notificationsEnabled:
          notificationsEnabled ?? this.notificationsEnabled,
      dialerPackage: dialerPackage ?? this.dialerPackage,
      multiWindow: multiWindow ?? this.multiWindow,
      lockTaskActive: lockTaskActive ?? this.lockTaskActive,
    );
  }
}
