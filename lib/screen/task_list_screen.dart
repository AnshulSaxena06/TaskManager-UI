import 'package:flutter/material.dart';
import 'package:taskmanager3/model/task.dart';
import 'package:taskmanager3/widgets/task_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskmanager3/provider/task_provider.dart';

class TaskListScreen extends ConsumerWidget {
   TaskListScreen({super.key});
  @override
  Widget build(BuildContext context,WidgetRef ref) {

    

    final tasks = ref.watch(taskProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tasks'), centerTitle: true),
      body: ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          // The TaskCard will now receive tasks from the provider
          return TaskCard(task: tasks[index]);
        },
      ),
    );
  }
}
