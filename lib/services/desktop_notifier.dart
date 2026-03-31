import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/session_phase.dart';
import '../core/time_formatters.dart';

abstract interface class PhaseAlertNotifier {
  bool get supportsNativeNotifications;

  Future<void> initialize();

  Future<void> announcePhase({
    required SessionPhase phase,
    required Duration duration,
  });
}

class DesktopNotifier implements PhaseAlertNotifier {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  int _nextNotificationId = 1;
  bool _initialized = false;

  @override
  bool get supportsNativeNotifications =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.linux;

  @override
  Future<void> initialize() async {
    if (!supportsNativeNotifications) {
      _initialized = true;
      return;
    }

    const settings = InitializationSettings(
      linux: LinuxInitializationSettings(
        defaultActionName: 'Open Dev Eye Care',
      ),
    );

    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  @override
  Future<void> announcePhase({
    required SessionPhase phase,
    required Duration duration,
  }) async {
    if (!_initialized || !supportsNativeNotifications) {
      return;
    }

    final title = switch (phase) {
      SessionPhase.focus => 'Back to focus',
      SessionPhase.eyeBreak => 'Eye break starts now',
    };
    final body = switch (phase) {
      SessionPhase.focus =>
        'Break finished. Settle in for ${formatSpokenDuration(duration)} of focus.',
      SessionPhase.eyeBreak =>
        'Look 20 feet away for ${formatSpokenDuration(duration)}.',
    };

    final details = NotificationDetails(
      linux: LinuxNotificationDetails(
        category: LinuxNotificationCategory.presence,
        urgency: phase == SessionPhase.eyeBreak
            ? LinuxNotificationUrgency.critical
            : LinuxNotificationUrgency.normal,
        defaultActionName: 'Open Dev Eye Care',
        sound: ThemeLinuxSound(
          phase == SessionPhase.eyeBreak ? 'alarm-clock-elapsed' : 'complete',
        ),
      ),
    );

    await _plugin.show(
      id: _nextNotificationId++,
      title: title,
      body: body,
      notificationDetails: details,
    );
  }
}
