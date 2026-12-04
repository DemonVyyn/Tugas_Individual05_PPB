import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/task_cubit.dart';
import '../models/task_model.dart';
import 'priority_badge.dart';

class TaskTile extends StatelessWidget {
  final Task task;

  const TaskTile({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        leading: Checkbox(
          value: task.isDone,
          onChanged: (_) => context.read<TaskCubit>().toggleTaskStatus(task.id),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: task.isDone ? TextDecoration.lineThrough : null,
            color: task.isDone
                ? Theme.of(context).colorScheme.onSurfaceVariant
                : null,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: PriorityBadge(priority: task.priority),
        ),
        trailing: IconButton(
          tooltip: 'Hapus tugas',
          icon: const Icon(Icons.delete_outline_rounded),
          onPressed: () => context.read<TaskCubit>().deleteTask(task.id),
        ),
      ),
    );
  }
}
