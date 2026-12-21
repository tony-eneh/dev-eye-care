import 'package:flutter/material.dart';

import 'core/eye_care_controller.dart';
import 'theme/app_theme.dart';
import 'theme/motion.dart';
import 'ui/eye_care_dashboard.dart';

class DevEyeCareApp extends StatelessWidget {
  const DevEyeCareApp({super.key, required this.controller});

  final EyeCareController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dev Eye Care',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      themeAnimationDuration: AppMotion.base,
      themeAnimationCurve: AppMotion.curve,
      home: EyeCareDashboard(controller: controller),
    );
  }
}
