import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:taskmanager3/model/task.dart';
import 'package:taskmanager3/data/list.dart';
import 'package:hive/hive.dart'; // Make sure this path is correct

// Define constants for the database
const String TASK_BOX_NAME = 'tasks_box';
const String TASK_LIST_KEY = 'task_list';

class TaskNotifier extends StateNotifier<List<Task>> {
  // Get the box instance that was opened in main.dart
  final Box<String> _taskBox = Hive.box<String>(TASK_BOX_NAME);

  TaskNotifier() : super([]) {
    // Load tasks from the database when the app starts
    _loadTasks();
  }

  // --- Database Methods ---

  Future<void> _loadTasks() async {
    final tasksJsonString = _taskBox.get(TASK_LIST_KEY);

    if (tasksJsonString != null) {
      final List<dynamic> decodedJson = jsonDecode(tasksJsonString);
      state = decodedJson
          .map((json) => Task.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      // If the database is empty, load some initial mock data
      state = DummyTask();
      _saveTasks(); // Save the initial data to the database
    }
  }

  Future<void> _saveTasks() async {
    final List<Map<String, dynamic>> tasksJson = state
        .map((task) => task.toJson())
        .toList();
    await _taskBox.put(TASK_LIST_KEY, jsonEncode(tasksJson));
  }

  // --- State Update Methods ---

  void startTask(String id) {
    state = [
      for (final task in state)
        if (task.id == id)
          task.copyWith(started: true, startedDate: DateTime.now())
        else
          task,
    ];
    _saveTasks(); // Save changes to the database
  }

  void completeTask(String id) {
    state = [
      for (final task in state)
        if (task.id == id)
          task.copyWith(completed: true, completedAt: DateTime.now())
        else
          task,
    ];
    _saveTasks(); // Save changes to the database
  }

  void resetTask(String id) {
    state = [
      for (final task in state)
        if (task.id == id)
          task.copyWith(started: false, completed: false)
        else
          task,
    ];
    _saveTasks();
  }

  void deleteTask(String id) {
    List<Task> taskList = [];
    for (final task in state) {
      if (task.id != id) {
        taskList.add(task);
      }
    }
    state = [...taskList];
    _saveTasks();
  }

  void updateTaskDueDate(String taskId, DateTime newDueDate) {
    state = [
      for (final task in state)
        if (task.id == taskId) task.copyWith(dueDate: newDueDate) else task,
    ];
    _saveTasks(); // Save changes to the database
  }
}

final taskProvider = StateNotifierProvider<TaskNotifier, List<Task>>((ref) {
  return TaskNotifier();
});
