import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/desktop_notifier.dart';
import '../services/preferences_repository.dart';
import 'session_phase.dart';
import 'time_formatters.dart';
import 'timer_snapshot.dart';

class EyeCareController extends ChangeNotifier {
  EyeCareController({
    required SessionSnapshotStore store,
    required PhaseAlertNotifier notifier,
    DateTime Function()? clock,
  }) : _store = store,
       _notifier = notifier,
       _clock = clock ?? DateTime.now;

  final SessionSnapshotStore _store;
  final PhaseAlertNotifier _notifier;
  final DateTime Function() _clock;

  TimerSnapshot _snapshot = TimerSnapshot.defaults();
  Timer? _ticker;

  TimerSnapshot get snapshot => _snapshot;
  SessionPhase get phase => _snapshot.phase;
  bool get isRunning => _snapshot.isRunning;
  Duration get focusDuration => _snapshot.focusDuration;
  Duration get breakDuration => _snapshot.breakDuration;
  Duration get currentPhaseDuration => _snapshot.durationFor(phase);
  Duration get nextPhaseDuration => _snapshot.durationFor(phase.next);
  Duration get remaining => _effectiveRemaining(_clock());
  bool get notificationsAvailable => _notifier.supportsNativeNotifications;

  String get cadenceLabel =>
      '${formatCompactDuration(focusDuration)} focus • ${formatCompactDuration(breakDuration)} break';

  String get nextPhaseLabel => switch (phase.next) {
    SessionPhase.focus => 'Focus sprint',
    SessionPhase.eyeBreak => 'Eye break',
  };

  String get instruction => switch (phase) {
    SessionPhase.focus =>
      'Stay on task. Dev Eye Care will cue your next eye break automatically.',
    SessionPhase.eyeBreak =>
      'Look at something at least 20 feet away until this reset ends.',
  };

  String get statusDetail => switch (phase) {
    SessionPhase.focus =>
      'Next reset: ${formatCompactDuration(breakDuration)} away from the screen.',
    SessionPhase.eyeBreak =>
      'Next block: ${formatCompactDuration(focusDuration)} back in deep work mode.',
  };

  double get progress {
    final totalMilliseconds = currentPhaseDuration.inMilliseconds;
    if (totalMilliseconds <= 0) {
      return 0;
    }

    final elapsedMilliseconds =
        totalMilliseconds -
        remaining.inMilliseconds.clamp(0, totalMilliseconds);
    return (elapsedMilliseconds / totalMilliseconds).clamp(0.0, 1.0);
  }

  Future<void> initialize() async {
    await _notifier.initialize();

    final loadedSnapshot = await _store.load();
    _snapshot = loadedSnapshot;

    final corrected = _syncWithClock(notifyPhaseChange: false);
    _reconfigureTicker();
    if (corrected) {
      await _persist();
    }
    notifyListeners();
  }

  Future<void> toggleRunning() => isRunning ? pause() : start();

  Future<void> start() async {
    if (isRunning) {
      return;
    }

    final liveRemaining = remaining;
    _snapshot = _snapshot.copyWith(
      isRunning: true,
      remaining: liveRemaining,
      phaseEndsAt: _clock().add(liveRemaining),
    );
    _reconfigureTicker();
    await _persist();
    notifyListeners();
  }

  Future<void> pause() async {
    if (!isRunning) {
      return;
    }

    _snapshot = _snapshot.copyWith(
      isRunning: false,
      remaining: remaining,
      clearPhaseEndsAt: true,
    );
    _reconfigureTicker();
    await _persist();
    notifyListeners();
  }

  Future<void> reset() async {
    _snapshot = _snapshot.copyWith(
      phase: SessionPhase.focus,
      remaining: focusDuration,
      isRunning: false,
      clearPhaseEndsAt: true,
    );
    _reconfigureTicker();
    await _persist();
    notifyListeners();
  }

  Future<void> skip() async {
    final nextPhase = phase.next;
    final nextDuration = _snapshot.durationFor(nextPhase);
    _snapshot = _snapshot.copyWith(
      phase: nextPhase,
      remaining: nextDuration,
      phaseEndsAt: isRunning ? _clock().add(nextDuration) : null,
      clearPhaseEndsAt: !isRunning,
    );

    _reconfigureTicker();
    await _persist();
    notifyListeners();
    await _notifier.announcePhase(phase: nextPhase, duration: nextDuration);
  }

  Future<void> applySchedule({
    required Duration focus,
    required Duration eyeBreak,
  }) async {
    final focusDuration = _normalizeFocus(focus);
    final breakDuration = _normalizeBreak(eyeBreak);

    _snapshot = _snapshot.copyWith(
      focusDuration: focusDuration,
      breakDuration: breakDuration,
      phase: SessionPhase.focus,
      remaining: focusDuration,
      isRunning: false,
      clearPhaseEndsAt: true,
    );
    _reconfigureTicker();
    await _persist();
    notifyListeners();
  }

  Duration _normalizeFocus(Duration duration) {
    final seconds = duration.inSeconds.clamp(5 * 60, 3 * 60 * 60);
    return Duration(seconds: seconds);
  }

  Duration _normalizeBreak(Duration duration) {
    final seconds = duration.inSeconds.clamp(20, 30 * 60);
    return Duration(seconds: seconds);
  }

  Duration _effectiveRemaining(DateTime now) {
    if (!_snapshot.isRunning || _snapshot.phaseEndsAt == null) {
      return _snapshot.remaining;
    }

    final computed = _snapshot.phaseEndsAt!.difference(now);
    if (computed.isNegative) {
      return Duration.zero;
    }

    return computed;
  }

  bool _syncWithClock({required bool notifyPhaseChange}) {
    if (!_snapshot.isRunning || _snapshot.phaseEndsAt == null) {
      return false;
    }

    final now = _clock();
    final activeEnd = _snapshot.phaseEndsAt!;
    if (now.isBefore(activeEnd)) {
      final freshRemaining = activeEnd.difference(now);
      if (freshRemaining != _snapshot.remaining) {
        _snapshot = _snapshot.copyWith(remaining: freshRemaining);
      }
      return false;
    }

    var overflow = now.difference(activeEnd);
    var nextPhase = _snapshot.phase.next;
    var nextDuration = _snapshot.durationFor(nextPhase);

    while (overflow >= nextDuration) {
      overflow -= nextDuration;
      nextPhase = nextPhase.next;
      nextDuration = _snapshot.durationFor(nextPhase);
    }

    final freshRemaining = nextDuration - overflow;
    _snapshot = _snapshot.copyWith(
      phase: nextPhase,
      remaining: freshRemaining,
      phaseEndsAt: now.add(freshRemaining),
    );

    if (notifyPhaseChange) {
      unawaited(
        _notifier.announcePhase(phase: nextPhase, duration: nextDuration),
      );
    }

    return true;
  }

  void _reconfigureTicker() {
    _ticker?.cancel();
    if (!isRunning) {
      return;
    }

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      unawaited(_handleTick());
    });
  }

  Future<void> _handleTick() async {
    final phaseChanged = _syncWithClock(notifyPhaseChange: true);
    notifyListeners();
    if (phaseChanged) {
      await _persist();
    }
  }

  Future<void> _persist() => _store.save(
    _snapshot.copyWith(
      remaining: remaining,
      phaseEndsAt: isRunning ? _snapshot.phaseEndsAt : null,
      clearPhaseEndsAt: !isRunning,
    ),
  );

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
