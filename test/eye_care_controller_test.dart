import 'package:dev_eye_care/core/eye_care_controller.dart';
import 'package:dev_eye_care/core/session_phase.dart';
import 'package:dev_eye_care/core/timer_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

void main() {
  test(
    'initialization restores running focus into the correct break state',
    () async {
      var now = DateTime(2026, 3, 31, 12, 0, 0);
      final store = InMemorySnapshotStore(
        TimerSnapshot(
          focusDuration: const Duration(minutes: 20),
          breakDuration: const Duration(seconds: 20),
          phase: SessionPhase.focus,
          remaining: const Duration(seconds: 5),
          isRunning: true,
          phaseEndsAt: now.subtract(const Duration(seconds: 15)),
        ),
      );
      final notifier = FakeNotifier();
      final controller = EyeCareController(
        store: store,
        notifier: notifier,
        clock: () => now,
      );

      await controller.initialize();

      expect(controller.phase, SessionPhase.eyeBreak);
      expect(controller.remaining, const Duration(seconds: 5));
      expect(controller.isRunning, isTrue);
      expect(store.savedSnapshots, isNotEmpty);
      expect(notifier.announcements, isEmpty);
    },
  );

  test('skip moves to next phase and announces it', () async {
    final now = DateTime(2026, 3, 31, 12, 0, 0);
    final store = InMemorySnapshotStore(TimerSnapshot.defaults());
    final notifier = FakeNotifier();
    final controller = EyeCareController(
      store: store,
      notifier: notifier,
      clock: () => now,
    );

    await controller.initialize();
    await controller.start();
    await controller.skip();

    expect(controller.phase, SessionPhase.eyeBreak);
    expect(controller.isRunning, isTrue);
    expect(controller.remaining, const Duration(seconds: 20));
    expect(notifier.announcements, hasLength(1));
    expect(notifier.announcements.single.$1, SessionPhase.eyeBreak);
  });
}
