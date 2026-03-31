import 'package:dev_eye_care/app.dart';
import 'package:dev_eye_care/core/eye_care_controller.dart';
import 'package:dev_eye_care/core/timer_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

void main() {
  testWidgets('renders dashboard defaults and toggles running state', (
    WidgetTester tester,
  ) async {
    final controller = EyeCareController(
      store: InMemorySnapshotStore(TimerSnapshot.defaults()),
      notifier: FakeNotifier(),
    );

    await controller.initialize();
    await tester.pumpWidget(DevEyeCareApp(controller: controller));

    expect(find.text('Dev Eye Care'), findsOneWidget);
    expect(find.text('Focus sprint'), findsWidgets);
    expect(find.text('20:00'), findsOneWidget);
    expect(find.textContaining('20m focus'), findsOneWidget);

    await tester.ensureVisible(find.text('Start focus'));
    await tester.tap(find.text('Start focus'));
    await tester.pumpAndSettle();

    expect(find.text('Pause timer'), findsOneWidget);

    await controller.pause();
    controller.dispose();
  });
}
