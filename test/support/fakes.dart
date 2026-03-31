import 'package:dev_eye_care/core/session_phase.dart';
import 'package:dev_eye_care/core/timer_snapshot.dart';
import 'package:dev_eye_care/services/desktop_notifier.dart';
import 'package:dev_eye_care/services/preferences_repository.dart';

class InMemorySnapshotStore implements SessionSnapshotStore {
  InMemorySnapshotStore(this.snapshot);

  TimerSnapshot snapshot;
  final List<TimerSnapshot> savedSnapshots = <TimerSnapshot>[];

  @override
  Future<TimerSnapshot> load() async => snapshot;

  @override
  Future<void> save(TimerSnapshot value) async {
    snapshot = value;
    savedSnapshots.add(value);
  }
}

class FakeNotifier implements PhaseAlertNotifier {
  final List<(SessionPhase phase, Duration duration)> announcements =
      <(SessionPhase phase, Duration duration)>[];

  @override
  bool get supportsNativeNotifications => false;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> announcePhase({
    required SessionPhase phase,
    required Duration duration,
  }) async {
    announcements.add((phase, duration));
  }
}
