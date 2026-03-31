import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/eye_care_controller.dart';
import 'services/desktop_notifier.dart';
import 'services/preferences_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final controller = EyeCareController(
    store: SharedPrefsSessionSnapshotStore(preferences),
    notifier: DesktopNotifier(),
  );

  await controller.initialize();

  runApp(DevEyeCareApp(controller: controller));
}
