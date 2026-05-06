// lib/models/task.dart

import 'dart:convert';

enum TaskPriority { low, medium, high }

class Task {
  final String id;
  String title;
  String description;
  bool isCompleted;
  DateTime createdAt;
  DateTime dueDate;
  TaskPriority priority;
  bool notificationScheduled;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    required this.createdAt,
    required this.dueDate,
    this.priority = TaskPriority.medium,
    this.notificationScheduled = false,
  });

  bool get isOverdue =>
      !isCompleted && DateTime.now().isAfter(dueDate);

  Duration get timeRemaining => dueDate.difference(DateTime.now());

  String get timeRemainingText {
    if (isCompleted) return 'Completed';
    if (isOverdue) {
      final diff = DateTime.now().difference(dueDate);
      if (diff.inDays > 0) return 'Overdue by ${diff.inDays}d ${diff.inHours % 24}h';
      if (diff.inHours > 0) return 'Overdue by ${diff.inHours}h ${diff.inMinutes % 60}m';
      return 'Overdue by ${diff.inMinutes}m';
    }
    final rem = timeRemaining;
    if (rem.inDays > 0) return '${rem.inDays}d ${rem.inHours % 24}h left';
    if (rem.inHours > 0) return '${rem.inHours}h ${rem.inMinutes % 60}m left';
    if (rem.inMinutes > 0) return '${rem.inMinutes}m left';
    return 'Due soon!';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'isCompleted': isCompleted,
        'createdAt': createdAt.toIso8601String(),
        'dueDate': dueDate.toIso8601String(),
        'priority': priority.index,
        'notificationScheduled': notificationScheduled,
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'],
        title: json['title'],
        description: json['description'] ?? '',
        isCompleted: json['isCompleted'] ?? false,
        createdAt: DateTime.parse(json['createdAt']),
        dueDate: DateTime.parse(json['dueDate']),
        priority: TaskPriority.values[json['priority'] ?? 1],
        notificationScheduled: json['notificationScheduled'] ?? false,
      );

  Task copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? dueDate,
    TaskPriority? priority,
    bool? notificationScheduled,
  }) =>
      Task(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        isCompleted: isCompleted ?? this.isCompleted,
        createdAt: createdAt ?? this.createdAt,
        dueDate: dueDate ?? this.dueDate,
        priority: priority ?? this.priority,
        notificationScheduled: notificationScheduled ?? this.notificationScheduled,
      );

  static String encode(List<Task> tasks) =>
      jsonEncode(tasks.map((t) => t.toJson()).toList());

  static List<Task> decode(String tasks) =>
      (jsonDecode(tasks) as List)
          .map((item) => Task.fromJson(item))
          .toList();
}
