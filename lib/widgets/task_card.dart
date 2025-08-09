import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:taskmanager3/model/task.dart';
import 'package:taskmanager3/provider/task_provider.dart';

class TaskCard extends ConsumerWidget {
  const TaskCard({super.key, required this.task});
  final Task task;

  String _getOverdueString(DateTime dueDate) {
    final now = DateTime.now();
    if (now.isBefore(dueDate)) {
      
      return 'Due: ${DateFormat.MMMd().format(dueDate)}';
    }
    final difference = now.difference(dueDate);
    final hours = difference.inHours;
    final minutes = difference.inMinutes % 60;
    return 'Overdue - ${hours}h ${minutes}m';
  }

  Widget _buildActionButton(WidgetRef ref) {
    if (task.completed) {
      return const Text(
        'Completed',
        style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
      );
    }
    if (task.started) {
      return TextButton.icon(
        onPressed: () => ref.read(taskProvider.notifier).completeTask(task.id),
        icon: const Icon(Icons.check, color: Colors.green, size: 16),
        label: const Text(
          'Mark as complete',
          style: TextStyle(color: Colors.green),
        ),
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          alignment: Alignment.centerRight,
        ),
      );
    }
    return TextButton.icon(
      onPressed: () => ref.read(taskProvider.notifier).startTask(task.id),
      icon: Icon(Icons.play_arrow, color: Colors.deepPurple.shade400, size: 20),
      label: Text(
        'Start Task',
        style: TextStyle(
          color: Colors.deepPurple.shade400,
          fontWeight: FontWeight.bold,
        ),
      ),
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        alignment: Alignment.centerRight,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GlobalKey _menuInkWellKey = GlobalKey();

    void _showOverflowMenu(final Task task) {
      final RenderBox renderBox =
          _menuInkWellKey.currentContext!.findRenderObject() as RenderBox;
      final Offset offset = renderBox.localToGlobal(Offset.zero);
      final position = RelativeRect.fromLTRB(
        offset.dx,
        offset.dy + renderBox.size.height,
        offset.dx + renderBox.size.width,
        offset.dy + renderBox.size.height,
      );

      showMenu<String>(
        context: context,
        position: position,
        items: [
          const PopupMenuItem<String>(value: 'reset', child: Text('Reset')),
          const PopupMenuItem<String>(value: 'remove', child: Text('Remove')),
        ],
        elevation: 8.0,
      ).then((String? value) {
        if (value == 'reset') {
          ref.read(taskProvider.notifier).resetTask(task.id);
        } else if (value == 'remove') {
          ref.read(taskProvider.notifier).deleteTask(task.id);
        }
      });
    }

    final isOverdue =
        task.dueDate != null &&
        !task.completed &&
        DateTime.now().isAfter(task.dueDate!);

    return Card(
      color: task.completed ? Colors.grey.shade200 : null,
      elevation: 1.0,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        task.title,
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        key: _menuInkWellKey,
                        onTap: () => {_showOverflowMenu(task)},
                        child: const Icon(
                          Icons.more_vert,
                          size: 18,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    task.subtitle,
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade800,
                      ),
                      children: <TextSpan>[
                        TextSpan(text: task.assignee),
                        if (task.highPriority)
                          const TextSpan(
                            text: ' High Priority',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // --- Feature: Edit Deadline ---
                GestureDetector(
                  onTap: () async {
                    // Don't allow editing the date if the task is already completed.
                    if (task.completed) return;

                    final newDate = await showDatePicker(
                      context: context,
                      initialDate: task.dueDate ?? DateTime.now(),
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 30),
                      ),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );

                    if (newDate != null) {
                      // Call the notifier method to update the state.
                      ref
                          .read(taskProvider.notifier)
                          .updateTaskDueDate(task.id, newDate);
                    }
                  },
                  child: Row(
                    children: [
                      if (task.dueDate != null)
                        Text(
                          _getOverdueString(task.dueDate!),
                          style: TextStyle(
                            color: isOverdue
                                ? Colors.red
                                : Colors.grey.shade600,
                            fontWeight: isOverdue
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 15,
                          ),
                        ),
                      const SizedBox(width: 4),
                      // Only show the edit icon for active tasks
                      if (!task.completed)
                        const Icon(
                          Icons.open_in_new,
                          size: 14,
                          color: Colors.grey,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                // --- Feature: Edit Icon for Start Date ---
                Row(
                  children: [
                    if (task.startedDate != null)
                      Text(
                        'Started: ${DateFormat.MMMd().format(task.startedDate!)}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    // Only show the edit icon if the task is NOT started.
                    if (!task.started)
                      const Padding(
                        padding: EdgeInsets.only(left: 4.0),
                        child: Icon(Icons.edit, size: 14, color: Colors.grey),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildActionButton(ref),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
