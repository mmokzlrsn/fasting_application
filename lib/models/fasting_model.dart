class FastingSession {
  final String id;
  final DateTime startTime;
  final DateTime? endTime;
  final Duration targetDuration;

  FastingSession({
    required this.id,
    required this.startTime,
    required this.targetDuration,
    this.endTime,
  });

  bool get isActive => endTime == null;

  Duration get elapsed {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime);
  }

  double get progress {
    if (!isActive && endTime != null) return 1.0;
    final elapsedSession = DateTime.now().difference(startTime);
    final total = targetDuration.inSeconds;
    if (total == 0) return 0.0;
    return (elapsedSession.inSeconds / total).clamp(0.0, 1.0);
  }
}
