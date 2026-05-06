// lib/providers/task_provider.dart

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';

enum FilterType { all, pending, completed, overdue }

class TaskProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();
  final NotificationService _notifications = NotificationService();
  final Uuid _uuid = const Uuid();

  List<Task> _tasks = [];
  FilterType _currentFilter = FilterType.all;
  String _searchQuery = '';
  bool _isLoading = true;
  Timer? _ticker;

  // ── Getters ──────────────────────────────────────────────────────────────
  List<Task> get allTasks => _tasks;
  FilterType get currentFilter => _currentFilter;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;

  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get pendingCount => _tasks.where((t) => !t.isCompleted).length;
  int get overdueCount => _tasks.where((t) => t.isOverdue).length;

  List<Task> get filteredTasks {
    List<Task> result = List.from(_tasks);

    // Apply filter
    switch (_currentFilter) {
      case FilterType.all:
        break;
      case FilterType.pending:
        result = result.where((t) => !t.isCompleted && !t.isOverdue).toList();
        break;
      case FilterType.completed:
        result = result.where((t) => t.isCompleted).toList();
        break;
      case FilterType.overdue:
        result = result.where((t) => t.isOverdue).toList();
        break;
    }

    // Apply search
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where((t) =>
              t.title.toLowerCase().contains(q) ||
              t.description.toLowerCase().contains(q))
          .toList();
    }

    // Sort: overdue first, then by due date
    result.sort((a, b) {
      if (a.isOverdue && !b.isOverdue) return -1;
      if (!a.isOverdue && b.isOverdue) return 1;
      if (a.isCompleted && !b.isCompleted) return 1;
      if (!a.isCompleted && b.isCompleted) return -1;
      return a.dueDate.compareTo(b.dueDate);
    });

    return result;
  }

  // ── Initialization ────────────────────────────────────────────────────────
  Future<void> initialize() async {
    await _notifications.initialize();
    _tasks = await _storage.loadTasks();
    _isLoading = false;
    notifyListeners();
    _checkOverdueTasks();
    _startTicker();
  }

  // Fires every 30 seconds to refresh time displays and detect newly overdue tasks
  void _startTicker() {
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      _checkOverdueTasks();
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  // Track which tasks we already notified so we don't spam
  final Set<String> _notifiedOverdue = {};

  void _checkOverdueTasks() {
    for (final task in _tasks) {
      if (task.isOverdue && !_notifiedOverdue.contains(task.id)) {
        _notifiedOverdue.add(task.id);
        _notifications.showOverdueNotification(task);
      }
      // Remove from set if task is completed so it can re-notify if uncompleted
      if (task.isCompleted) {
        _notifiedOverdue.remove(task.id);
      }
    }
  }

  // ── CRUD ──────────────────────────────────────────────────────────────────
  Future<void> addTask({
    required String title,
    String description = '',
    required DateTime dueDate,
    TaskPriority priority = TaskPriority.medium,
  }) async {
    final task = Task(
      id: _uuid.v4(),
      title: title,
      description: description,
      dueDate: dueDate,
      createdAt: DateTime.now(),
      priority: priority,
    );

    _tasks.add(task);
    await _persist();
    await _notifications.scheduleTaskNotification(task);
    notifyListeners();
  }

  Future<void> updateTask(Task updated) async {
    final idx = _tasks.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return;
    _tasks[idx] = updated;
    await _persist();
    await _notifications.scheduleTaskNotification(updated);
    notifyListeners();
  }

  Future<void> toggleComplete(String id) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final task = _tasks[idx];
    _tasks[idx] = task.copyWith(isCompleted: !task.isCompleted);

    if (_tasks[idx].isCompleted) {
      await _notifications.cancelNotification(id);
    } else {
      await _notifications.scheduleTaskNotification(_tasks[idx]);
    }

    await _persist();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _notifications.cancelNotification(id);
    await _persist();
    notifyListeners();
  }

  Future<void> deleteCompleted() async {
    final completed = _tasks.where((t) => t.isCompleted).toList();
    for (final t in completed) {
      await _notifications.cancelNotification(t.id);
    }
    _tasks.removeWhere((t) => t.isCompleted);
    await _persist();
    notifyListeners();
  }

  // ── Filter & Search ───────────────────────────────────────────────────────
  void setFilter(FilterType filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  // ── Persistence ───────────────────────────────────────────────────────────
  Future<void> _persist() => _storage.saveTasks(_tasks);
}