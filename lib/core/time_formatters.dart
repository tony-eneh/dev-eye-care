String formatCountdown(Duration duration) {
  final totalSeconds = duration.inSeconds.clamp(0, 359999);
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;

  if (hours > 0) {
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
}

String formatCompactDuration(Duration duration) {
  final totalSeconds = duration.inSeconds;

  if (totalSeconds % 3600 == 0 && totalSeconds >= 3600) {
    return '${totalSeconds ~/ 3600}h';
  }

  if (totalSeconds % 60 == 0) {
    return '${totalSeconds ~/ 60}m';
  }

  if (totalSeconds >= 60) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes}m ${seconds}s';
  }

  return '${totalSeconds}s';
}

String formatSpokenDuration(Duration duration) {
  final totalSeconds = duration.inSeconds;

  if (totalSeconds >= 3600) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    if (minutes == 0) {
      return '$hours hour${hours == 1 ? '' : 's'}';
    }
    return '$hours hour${hours == 1 ? '' : 's'} $minutes minute${minutes == 1 ? '' : 's'}';
  }

  if (totalSeconds >= 60) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    if (seconds == 0) {
      return '$minutes minute${minutes == 1 ? '' : 's'}';
    }
    return '$minutes minute${minutes == 1 ? '' : 's'} $seconds second${seconds == 1 ? '' : 's'}';
  }

  return '$totalSeconds second${totalSeconds == 1 ? '' : 's'}';
}
