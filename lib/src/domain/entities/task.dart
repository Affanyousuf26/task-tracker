import 'package:flutter/foundation.dart';

enum TaskStatus { pending, completed, assigned }

enum TaskPriority { low, medium, high }

@immutable
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.dueAt,
    required this.priority,
    required this.status,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    required this.reminderMinutes,
  });

  final int? id;
  final String title;
  final String description;
  final DateTime? dueAt;
  final TaskPriority priority;
  final TaskStatus status;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<int> reminderMinutes;

  Task copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? dueAt,
    TaskPriority? priority,
    TaskStatus? status,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<int>? reminderMinutes,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueAt: dueAt ?? this.dueAt,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    );
  }
}
