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
  static const String _androidChannelId = 'phase_alerts_v2';
  static const String _androidChannelName = 'Phase change alerts';
  static const String _androidChannelDescription =
      'Audible reminders when focus and eye break phases change.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  int _nextNotificationId = 1;
  bool _initialized = false;

  @override
  bool get supportsNativeNotifications =>
      !kIsWeb &&
      switch (defaultTargetPlatform) {
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.linux ||
        TargetPlatform.macOS => true,
        TargetPlatform.fuchsia || TargetPlatform.windows => false,
      };

  @override
  Future<void> initialize() async {
    if (!supportsNativeNotifications) {
      _initialized = true;
      return;
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('app_icon'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: true,
        requestSoundPermission: true,
        defaultPresentAlert: true,
        defaultPresentSound: true,
        defaultPresentBanner: true,
        defaultPresentList: true,
      ),
      linux: LinuxInitializationSettings(
        defaultActionName: 'Open Dev Eye Care',
      ),
      macOS: DarwinInitializationSettings(
        requestAlertPermission: true,
        requestSoundPermission: true,
        defaultPresentAlert: true,
        defaultPresentSound: true,
        defaultPresentBanner: true,
        defaultPresentList: true,
      ),
    );

    await _plugin.initialize(settings: settings);
    await _requestMobileNotificationPermission();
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
      android: AndroidNotificationDetails(
        _androidChannelId,
        _androidChannelName,
        channelDescription: _androidChannelDescription,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        category: phase == SessionPhase.eyeBreak
            ? AndroidNotificationCategory.alarm
            : AndroidNotificationCategory.reminder,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        presentBanner: true,
        presentList: true,
      ),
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
      macOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        presentBanner: true,
        presentList: true,
      ),
    );

    await _plugin.show(
      id: _nextNotificationId++,
      title: title,
      body: body,
      notificationDetails: details,
    );
  }

  Future<void> _requestMobileNotificationPermission() async {
    if (kIsWeb) {
      return;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
      case TargetPlatform.iOS:
        await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true);
      case TargetPlatform.macOS:
        await _plugin
            .resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true);
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        return;
    }
  }
}
