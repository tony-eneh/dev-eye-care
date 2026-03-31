enum SessionPhase {
  focus,
  eyeBreak;

  SessionPhase get next => switch (this) {
    SessionPhase.focus => SessionPhase.eyeBreak,
    SessionPhase.eyeBreak => SessionPhase.focus,
  };

  String get label => switch (this) {
    SessionPhase.focus => 'Focus sprint',
    SessionPhase.eyeBreak => 'Eye break',
  };

  String get shortLabel => switch (this) {
    SessionPhase.focus => 'FOCUS',
    SessionPhase.eyeBreak => 'BREAK',
  };

  String get headline => switch (this) {
    SessionPhase.focus => 'Deep focus, gentle reminders.',
    SessionPhase.eyeBreak => 'Look away. Reset your eyes.',
  };

  String get actionPrompt => switch (this) {
    SessionPhase.focus =>
      'Stay with the current task until your next eye reset.',
    SessionPhase.eyeBreak =>
      'Look at something 20 feet away and let your eyes relax.',
  };
}
