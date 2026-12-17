import 'package:dev_eye_care/app.dart';
import 'package:dev_eye_care/core/eye_care_controller.dart';
import 'package:dev_eye_care/core/timer_snapshot.dart';
import 'package:dev_eye_care/theme/app_theme.dart';
import 'package:dev_eye_care/theme/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

Future<EyeCareController> _controller() async {
  final controller = EyeCareController(
    store: InMemorySnapshotStore(TimerSnapshot.defaults()),
    notifier: FakeNotifier(),
  );
  await controller.initialize();
  return controller;
}

/// Sets the platform reduce-motion flag (what MediaQuery.disableAnimations
/// reads) and a desktop-sized view, then returns [app] unchanged.
Widget _withMotion(WidgetTester tester, Widget app, {required bool reduced}) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(disableAnimations: reduced);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  tester.view.physicalSize = const Size(1366, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return app;
}

/// Effective opacity of [finder] after multiplying every FadeTransition above it.
double _opacityOf(WidgetTester tester, Finder finder) {
  var opacity = 1.0;
  for (final fade in tester.widgetList<FadeTransition>(
    find.ancestor(of: finder, matching: find.byType(FadeTransition)),
  )) {
    opacity *= fade.opacity.value;
  }
  return opacity;
}

void main() {
  test('motion tokens match the shared brief', () {
    expect(AppMotion.fast, const Duration(milliseconds: 150));
    expect(AppMotion.base, const Duration(milliseconds: 250));
    expect(AppMotion.slow, const Duration(milliseconds: 400));
    expect(AppMotion.curve, Curves.easeOutCubic);
    expect(AppMotion.pressScale, 0.98);
    expect(AppMotion.staggerDelay(0), Duration.zero);
    expect(AppMotion.staggerDelay(3), const Duration(milliseconds: 150));
    // Capped at 6 steps so long lists never crawl.
    expect(AppMotion.staggerDelay(40), const Duration(milliseconds: 300));
  });

  test('theme uses the shared page transition on every platform', () {
    final builders = buildAppTheme().pageTransitionsTheme.builders;
    for (final platform in TargetPlatform.values) {
      expect(builders[platform], isA<AppPageTransitionsBuilder>());
    }
  });

  testWidgets('route transition fades in with full motion', (tester) async {
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navKey,
        theme: buildAppTheme(),
        home: const Text('home'),
      ),
    );
    navKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const Text('next page')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(_opacityOf(tester, find.text('next page')), lessThan(1));
    await tester.pumpAndSettle();
    expect(_opacityOf(tester, find.text('next page')), 1);
  });

  testWidgets('route transition is instant with reduced motion', (
    tester,
  ) async {
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      _withMotion(
        tester,
        MaterialApp(
          navigatorKey: navKey,
          theme: buildAppTheme(),
          home: const Text('home'),
        ),
        reduced: true,
      ),
    );
    navKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const Text('next page')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    expect(_opacityOf(tester, find.text('next page')), 1);
    await tester.pumpAndSettle();
  });

  testWidgets('schedule dialog animates in with full motion', (tester) async {
    final controller = await _controller();
    await tester.pumpWidget(
      _withMotion(
        tester,
        DevEyeCareApp(controller: controller),
        reduced: false,
      ),
    );
    await tester.ensureVisible(find.text('Tune schedule'));
    await tester.tap(find.text('Tune schedule'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(_opacityOf(tester, find.text('Tune your schedule')), lessThan(1));
    await tester.pumpAndSettle();
    expect(_opacityOf(tester, find.text('Tune your schedule')), 1);
    controller.dispose();
  });

  testWidgets('reduced motion: dialog and state swaps show at once', (
    tester,
  ) async {
    final controller = await _controller();
    await tester.pumpWidget(
      _withMotion(tester, DevEyeCareApp(controller: controller), reduced: true),
    );

    // Dialog is fully visible on the first frame, nothing hidden.
    await tester.ensureVisible(find.text('Tune schedule'));
    await tester.tap(find.text('Tune schedule'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Tune your schedule'), findsOneWidget);
    expect(_opacityOf(tester, find.text('Tune your schedule')), 1);
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Tune your schedule'), findsNothing);

    // Phase swap replaces the copy immediately, without a cross-fade.
    await controller.skip();
    await tester.pump();
    await tester.pump();
    expect(find.text('Look away. Reset your eyes.'), findsOneWidget);
    expect(find.text('Deep focus, gentle reminders.'), findsNothing);
    expect(_opacityOf(tester, find.text('Look away. Reset your eyes.')), 1);

    await controller.pause();
    controller.dispose();
  });

  testWidgets('full motion: phase swap cross-fades the summary copy', (
    tester,
  ) async {
    final controller = await _controller();
    await tester.pumpWidget(
      _withMotion(
        tester,
        DevEyeCareApp(controller: controller),
        reduced: false,
      ),
    );
    await controller.skip();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('Look away. Reset your eyes.'), findsOneWidget);
    expect(
      _opacityOf(tester, find.text('Look away. Reset your eyes.')),
      lessThan(1),
    );
    await tester.pumpAndSettle();
    expect(find.text('Deep focus, gentle reminders.'), findsNothing);
    expect(_opacityOf(tester, find.text('Look away. Reset your eyes.')), 1);
    await controller.pause();
    controller.dispose();
  });

  testWidgets('press feedback scales buttons to 0.98 and back', (tester) async {
    final controller = await _controller();
    await tester.pumpWidget(
      _withMotion(
        tester,
        DevEyeCareApp(controller: controller),
        reduced: false,
      ),
    );
    final reset = find.text('Reset');
    await tester.ensureVisible(reset);
    await tester.pumpAndSettle();
    final scale = find.ancestor(
      of: reset,
      matching: find.byType(AnimatedScale),
    );
    final gesture = await tester.startGesture(tester.getCenter(reset));
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(scale.first).scale, 0.98);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(scale.first).scale, 1);
    await controller.pause();
    controller.dispose();
  });

  testWidgets('entrance helper fades in, and is a no-op with reduced motion', (
    tester,
  ) async {
    Widget host() => MaterialApp(
      home: Builder(
        builder: (context) =>
            const Text('item').motionEntrance(context, index: 2),
      ),
    );

    await tester.pumpWidget(_withMotion(tester, host(), reduced: true));
    expect(find.byType(Opacity), findsNothing);
    expect(find.text('item'), findsOneWidget);

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    expect(find.text('item'), findsOneWidget);
  });
}
