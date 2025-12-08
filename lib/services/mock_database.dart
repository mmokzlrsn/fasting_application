import 'dart:async';
import '../models/fasting_model.dart';

class MockDatabaseService {
  // Singleton pattern
  static final MockDatabaseService _instance = MockDatabaseService._internal();
  factory MockDatabaseService() => _instance;
  MockDatabaseService._internal();

  FastingSession? _currentSession;
  final List<FastingSession> _history = [];

  // Simulate database delay
  Future<void> _simulateDelay() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<FastingSession?> getCurrentFast() async {
    await _simulateDelay();
    return _currentSession;
  }

  Future<void> startFast(DateTime startTime, Duration targetDuration) async {
    await _simulateDelay();
    if (_currentSession != null) {
      throw Exception('A fast is already active');
    }
    _currentSession = FastingSession(
      id: DateTime.now().toIso8601String(),
      startTime: startTime,
      targetDuration: targetDuration,
    );
  }

  Future<void> endFast(DateTime endTime) async {
    await _simulateDelay();
    if (_currentSession == null) {
      throw Exception('No active fast to end');
    }

    // Create a completed session
    final completedSession = FastingSession(
      id: _currentSession!.id,
      startTime: _currentSession!.startTime,
      targetDuration: _currentSession!.targetDuration,
      endTime: endTime,
    );

    _history.add(completedSession);
    _currentSession = null;
  }

  Future<List<FastingSession>> getHistory() async {
    await _simulateDelay();
    return List.from(_history);
  }

  Future<void> deleteSession(String id) async {
    await _simulateDelay();
    _history.removeWhere((session) => session.id == id);
  }
}
