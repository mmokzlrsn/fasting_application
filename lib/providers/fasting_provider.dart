import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/fasting_model.dart';
import '../services/mock_database.dart';

class FastingProvider extends ChangeNotifier {
  final MockDatabaseService _db = MockDatabaseService();

  FastingSession? _currentSession;
  Timer? _timer;

  FastingSession? get currentSession => _currentSession;
  bool get isFasting => _currentSession?.isActive ?? false;
  Duration get elapsed => _currentSession?.elapsed ?? Duration.zero;

  List<FastingSession> _history = [];
  List<FastingSession> get history => List.unmodifiable(_history);

  FastingProvider() {
    _init();
  }

  Future<void> _init() async {
    _currentSession = await _db.getCurrentFast();
    _history = await _db.getHistory();
    if (isFasting) {
      _startTimer();
    }
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      notifyListeners(); // Trigger UI rebuild every second for timer update
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> startFast([DateTime? startTime]) async {
    // Default 16 hours for now
    final duration = const Duration(hours: 16);
    final start = startTime ?? DateTime.now();

    await _db.startFast(start, duration);
    _currentSession = FastingSession(
      id: 'temp_id', // DB would return real ID, mocking for now update
      startTime: start,
      targetDuration: duration,
    );

    _startTimer();
    notifyListeners();
  }

  Future<void> endFast() async {
    if (!isFasting) return;

    final endTime = DateTime.now();
    await _db.endFast(endTime);

    _stopTimer();
    _currentSession = null;
    notifyListeners();
  }

  Future<void> deleteSession(String id) async {
    await _db.deleteSession(id);
    _history = await _db.getHistory();
    notifyListeners();
  }
}
