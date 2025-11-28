import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../models/task.dart';
import '../providers/tasks_provider.dart';
import '../l10n/app_localizations.dart';
import 'add_task_sheet.dart';

class TaskTile extends ConsumerWidget {
  final Task task;
  const TaskTile({super.key, required this.task});

  Color _priorityColor(BuildContext context) {
    switch (task.priority) {
      case Priority.low:
        return Colors.blueGrey;
      case Priority.normal:
        return Theme.of(context).colorScheme.primary;
      case Priority.high:
        return Colors.deepOrange;
      case Priority.urgent:
        return Colors.redAccent;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final notifier = ref.read(tasksProvider.notifier);
    final color = _priorityColor(context);
    return Slidable(
      key: ValueKey(task.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (_) async {
              await showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                backgroundColor: Colors.transparent,
                builder: (_) => AddTaskSheet(task: task),
              );
            },
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: t.edit,
          ),
          SlidableAction(
            onPressed: (_) async {
              final wasDone = task.isDone;
              await notifier.toggleDone(task);
              if (!wasDone && task.isDone) {
                final msg = AppLocalizations.of(context).congratsDone;
                // ignore if scaffold not found
                final messenger = ScaffoldMessenger.maybeOf(context);
                messenger?.showSnackBar(
                  SnackBar(
                    content: Text(msg),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            icon: task.isDone ? Icons.undo : Icons.check,
            label: task.isDone ? t.undo : t.complete,
          ),
          SlidableAction(
            onPressed: (_) => notifier.deleteTask(task),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: t.deleteLbl,
          ),
        ],
      ),
      child: InkWell(
        onTap: () => notifier.toggleDone(task),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              if (task.imagePath != null &&
                  task.imagePath!.isNotEmpty &&
                  !kIsWeb)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(task.imagePath!),
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                    ),
                  ),
                )
              else ...[
                Container(
                  width: 6,
                  height: 46,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        decoration: task.isDone
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (task.dueAt != null)
                          Row(
                            children: [
                              const Icon(Icons.event, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '${task.dueAt!.year}/${task.dueAt!.month}/${task.dueAt!.day}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        if (task.notes != null && task.notes!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.notes, size: 16),
                        ],
                      ],
                    ),
                    if (task.tags.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: -4,
                        children: task.tags.take(6).map((tag) {
                          final chipColor = color.withOpacity(0.15);
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: chipColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: color.withOpacity(0.25),
                              ),
                            ),
                            child: Text(
                              tag,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              Checkbox(
                value: task.isDone,
                onChanged: (_) => notifier.toggleDone(task),
                shape: const StadiumBorder(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
