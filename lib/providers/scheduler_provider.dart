import 'package:flutter/foundation.dart';

import '../managers/scheduler_manager.dart';
import '../models/scheduler_task.dart';

class SchedulerProvider extends ChangeNotifier {
  SchedulerProvider(this._schedulerManager);

  final SchedulerManager _schedulerManager;

  DateTime _selectedDate = DateTime.now();
  List<SchedulerTask> _queueTasks = const [];
  List<SchedulerTask> _historyTasks = const [];
  List<SchedulerTask> _completedTasks = const [];
  SchedulerTodaySummary _todaySummary = const SchedulerTodaySummary(
    pending: 0,
    completed: 0,
    overdue: 0,
    urgent: 0,
    todayDeliveries: 0,
    todayPickups: 0,
  );
  bool _isLoading = false;
  String _searchQuery = '';
  String? _error;

  DateTime get selectedDate => _selectedDate;
  List<SchedulerTask> get queueTasks => _queueTasks;
  List<SchedulerTask> get historyTasks => _historyTasks;
  List<SchedulerTask> get completedTasks => _completedTasks;
  SchedulerTodaySummary get todaySummary => _todaySummary;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String? get error => _error;

  Future<void> loadOperationalQueue({DateTime? date}) async {
    _isLoading = true;
    _error = null;
    if (date != null) {
      _selectedDate = DateTime(date.year, date.month, date.day);
    }
    notifyListeners();

    try {
      _queueTasks = await _schedulerManager.getOperationalQueue(
        selectedDate: _selectedDate,
        searchQuery: _searchQuery,
      );
      _todaySummary = await _schedulerManager.getTodaySummary();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> nextDay() async {
    await loadOperationalQueue(
      date: _selectedDate.add(const Duration(days: 1)),
    );
  }

  Future<void> previousDay() async {
    await loadOperationalQueue(
      date: _selectedDate.subtract(const Duration(days: 1)),
    );
  }

  Future<void> setSearchQuery(String query) async {
    _searchQuery = query.trim();
    await loadOperationalQueue();
  }

  Future<void> loadHistory({int limit = 100, int offset = 0}) async {
    _historyTasks =
        await _schedulerManager.getHistory(limit: limit, offset: offset);
    notifyListeners();
  }

  Future<void> loadCompleted({DateTime? start, DateTime? end}) async {
    _completedTasks = await _schedulerManager.getCompleted(
      start: start,
      end: end,
    );
    notifyListeners();
  }

  Future<void> markTaskInProgress(int taskId) async {
    await _schedulerManager.markInProgress(taskId);
    await loadOperationalQueue();
  }

  Future<void> markTaskCompleted(int taskId) async {
    await _schedulerManager.markCompleted(taskId);
    await loadOperationalQueue();
  }

  Future<void> markTaskDeferred(int taskId) async {
    await _schedulerManager.markDeferred(taskId);
    await loadOperationalQueue();
  }

  Future<bool> createTask({
    required String title,
    required DateTime scheduledAt,
    required TaskPriority priority,
    String? notes,
  }) async {
    _error = null;
    notifyListeners();
    try {
      await _schedulerManager.createManualTask(
        title: title,
        scheduledAt: scheduledAt,
        priority: priority,
        notes: notes,
      );
      await loadOperationalQueue(date: scheduledAt);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> editTask({
    required int taskId,
    required String title,
    required DateTime scheduledAt,
    required TaskPriority priority,
    String? notes,
  }) async {
    _error = null;
    notifyListeners();
    try {
      await _schedulerManager.editTask(
        taskId: taskId,
        title: title,
        scheduledAt: scheduledAt,
        priority: priority,
        notes: notes,
      );
      await loadOperationalQueue(date: scheduledAt);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTask(int taskId) async {
    _error = null;
    notifyListeners();
    try {
      await _schedulerManager.deleteTask(taskId);
      await loadOperationalQueue();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
