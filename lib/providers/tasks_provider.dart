import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/task.dart';
import '../repositories/tasks_repository.dart';
import '../services/notifications.dart';

final tasksRepositoryProvider = Provider<TasksRepository>(
  (ref) => TasksRepository(),
);

final tasksProvider = NotifierProvider<TasksNotifier, List<Task>>(
  () => TasksNotifier(),
);

class TasksNotifier extends Notifier<List<Task>> {
  @override
  List<Task> build() {
    _refresh();
    return const [];
  }

  Future<void> _refresh() async {
    final repo = ref.read(tasksRepositoryProvider);
    final all = await repo.getAll();
    all.sort(_compare);
    state = all;
  }

  int _compare(Task a, Task b) {
    if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
    final ad = a.dueAt ?? DateTime(9999);
    final bd = b.dueAt ?? DateTime(9999);
    final cmp = ad.compareTo(bd);
    if (cmp != 0) return cmp;
    return b.priority.index.compareTo(a.priority.index);
  }

  Future<void> addTask({
    required String title,
    String? notes,
    DateTime? dueAt,
    Priority priority = Priority.normal,
    List<String> tags = const [],
    String? imagePath,
  }) async {
    final id = const Uuid().v4();
    final t = Task(
      id: id,
      title: title.trim(),
      notes: notes?.trim(),
      createdAt: DateTime.now(),
      dueAt: dueAt,
      priority: priority,
      tags: tags,
      imagePath: imagePath,
    );
    await ref.read(tasksRepositoryProvider).upsert(t);
    if (t.dueAt != null) {
      await Notifications.scheduleHourlyUntil(
        t.id,
        title: t.title,
        dueAt: t.dueAt!,
      );
    }
    await _refresh();
  }

  Future<void> toggleDone(Task t) async {
    final updated = t.copyWith(isDone: !t.isDone);
    await ref.read(tasksRepositoryProvider).upsert(updated);
    if (updated.isDone) {
      await Notifications.cancelTask(updated.id);
    }
    await _refresh();
  }

  Future<void> deleteTask(Task t) async {
    await ref.read(tasksRepositoryProvider).delete(t.id);
    await _refresh();
  }

  Future<void> updateTask(Task t) async {
    await ref.read(tasksRepositoryProvider).upsert(t);
    // Reschedule if dueAt changed
    if (t.dueAt != null) {
      await Notifications.cancelTask(t.id);
      await Notifications.scheduleHourlyUntil(
        t.id,
        title: t.title,
        dueAt: t.dueAt!,
      );
    } else {
      await Notifications.cancelTask(t.id);
    }
    await _refresh();
  }
}

final todayTasksProvider = Provider<List<Task>>((ref) {
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day);
  final end = start.add(const Duration(days: 1));
  final tasks = ref.watch(tasksProvider);
  return tasks
      .where(
        (t) =>
            (t.dueAt ?? end).isAfter(start) && (t.dueAt ?? start).isBefore(end),
      )
      .toList();
});

final upcomingTasksProvider = Provider<List<Task>>((ref) {
  final now = DateTime.now();
  final end = DateTime(
    now.year,
    now.month,
    now.day,
  ).add(const Duration(days: 7));
  final tasks = ref.watch(tasksProvider);
  return tasks
      .where(
        (t) =>
            (t.dueAt != null) &&
            t.dueAt!.isAfter(DateTime.now()) &&
            t.dueAt!.isBefore(end),
      )
      .toList();
});
