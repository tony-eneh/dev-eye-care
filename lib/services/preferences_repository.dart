import 'package:shared_preferences/shared_preferences.dart';

import '../core/session_phase.dart';
import '../core/timer_snapshot.dart';

abstract interface class SessionSnapshotStore {
  Future<TimerSnapshot> load();

  Future<void> save(TimerSnapshot snapshot);
}

class SharedPrefsSessionSnapshotStore implements SessionSnapshotStore {
  SharedPrefsSessionSnapshotStore(this._preferences);

  final SharedPreferences _preferences;

  static const _focusSecondsKey = 'focus_seconds';
  static const _breakSecondsKey = 'break_seconds';
  static const _phaseKey = 'phase';
  static const _remainingSecondsKey = 'remaining_seconds';
  static const _runningKey = 'is_running';
  static const _phaseEndsAtKey = 'phase_ends_at_ms';

  @override
  Future<TimerSnapshot> load() async {
    final focusDuration = Duration(
      seconds: _preferences.getInt(_focusSecondsKey) ?? 20 * 60,
    );
    final breakDuration = Duration(
      seconds: _preferences.getInt(_breakSecondsKey) ?? 20,
    );
    final phase = _phaseFromName(_preferences.getString(_phaseKey));
    final fallbackRemaining = switch (phase) {
      SessionPhase.focus => focusDuration,
      SessionPhase.eyeBreak => breakDuration,
    };
    final remainingDuration = Duration(
      seconds:
          _preferences.getInt(_remainingSecondsKey) ??
          fallbackRemaining.inSeconds,
    );
    final phaseEndsAtEpoch = _preferences.getInt(_phaseEndsAtKey);

    return TimerSnapshot(
      focusDuration: focusDuration,
      breakDuration: breakDuration,
      phase: phase,
      remaining: remainingDuration,
      isRunning: _preferences.getBool(_runningKey) ?? false,
      phaseEndsAt: phaseEndsAtEpoch == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(phaseEndsAtEpoch),
    );
  }

  @override
  Future<void> save(TimerSnapshot snapshot) async {
    await _preferences.setInt(
      _focusSecondsKey,
      snapshot.focusDuration.inSeconds,
    );
    await _preferences.setInt(
      _breakSecondsKey,
      snapshot.breakDuration.inSeconds,
    );
    await _preferences.setString(_phaseKey, snapshot.phase.name);
    await _preferences.setInt(
      _remainingSecondsKey,
      snapshot.remaining.inSeconds,
    );
    await _preferences.setBool(_runningKey, snapshot.isRunning);

    if (snapshot.phaseEndsAt == null) {
      await _preferences.remove(_phaseEndsAtKey);
    } else {
      await _preferences.setInt(
        _phaseEndsAtKey,
        snapshot.phaseEndsAt!.millisecondsSinceEpoch,
      );
    }
  }

  SessionPhase _phaseFromName(String? value) {
    for (final phase in SessionPhase.values) {
      if (phase.name == value) {
        return phase;
      }
    }

    return SessionPhase.focus;
  }
}
