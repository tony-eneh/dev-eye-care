import 'session_phase.dart';

class TimerSnapshot {
  const TimerSnapshot({
    required this.focusDuration,
    required this.breakDuration,
    required this.phase,
    required this.remaining,
    required this.isRunning,
    required this.phaseEndsAt,
  });

  final Duration focusDuration;
  final Duration breakDuration;
  final SessionPhase phase;
  final Duration remaining;
  final bool isRunning;
  final DateTime? phaseEndsAt;

  factory TimerSnapshot.defaults() => const TimerSnapshot(
    focusDuration: Duration(minutes: 20),
    breakDuration: Duration(seconds: 20),
    phase: SessionPhase.focus,
    remaining: Duration(minutes: 20),
    isRunning: false,
    phaseEndsAt: null,
  );

  Duration durationFor(SessionPhase value) => switch (value) {
    SessionPhase.focus => focusDuration,
    SessionPhase.eyeBreak => breakDuration,
  };

  TimerSnapshot copyWith({
    Duration? focusDuration,
    Duration? breakDuration,
    SessionPhase? phase,
    Duration? remaining,
    bool? isRunning,
    DateTime? phaseEndsAt,
    bool clearPhaseEndsAt = false,
  }) {
    return TimerSnapshot(
      focusDuration: focusDuration ?? this.focusDuration,
      breakDuration: breakDuration ?? this.breakDuration,
      phase: phase ?? this.phase,
      remaining: remaining ?? this.remaining,
      isRunning: isRunning ?? this.isRunning,
      phaseEndsAt: clearPhaseEndsAt ? null : (phaseEndsAt ?? this.phaseEndsAt),
    );
  }
}
