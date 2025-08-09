import 'package:flutter/foundation.dart';

@immutable
class Task {
  final String id;
  final String title;
  final String subtitle;
  final String assignee;
  final DateTime? startedDate;
  final DateTime? dueDate;
  final bool highPriority;
  final bool completed;
  final bool started;
  final DateTime? completedAt;

  const Task({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.assignee,
    this.startedDate,
    this.dueDate,
    this.highPriority = false,
    this.completed = false,
    this.started = false,
    this.completedAt,
  });

  Task copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? assignee,
    DateTime? startedDate,
    DateTime? dueDate,
    bool? highPriority,
    bool? completed,
    bool? started,
    DateTime? completedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      assignee: assignee ?? this.assignee,
      startedDate: startedDate ?? this.startedDate,
      dueDate: dueDate ?? this.dueDate,
      highPriority: highPriority ?? this.highPriority,
      completed: completed ?? this.completed,
      started: started ?? this.started,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  // Method to convert a Task object to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'assignee': assignee,
      'startedDate': startedDate?.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'highPriority': highPriority,
      'completed': completed,
      'started': started,
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  // Factory constructor to create a Task object from a JSON map
  factory Task.fromJson(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      subtitle: map['subtitle'],
      assignee: map['assignee'],
      startedDate: map['startedDate'] != null
          ? DateTime.parse(map['startedDate'])
          : null,
      dueDate: map['dueDate'] != null ? DateTime.parse(map['dueDate']) : null,
      highPriority: map['highPriority'] ?? false,
      completed: map['completed'] ?? false,
      started: map['started'] ?? false,
      completedAt: map['completedAt'] != null
          ? DateTime.parse(map['completedAt'])
          : null,
    );
  }
}
