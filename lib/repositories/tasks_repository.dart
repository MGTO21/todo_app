import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../models/task.dart';
import '../services/db.dart';

class TasksRepository {
  Future<Database> get _db async => AppDatabase.instance();

  Task _fromRow(Map<String, Object?> row) {
    return Task(
      id: row['id'] as String,
      title: row['title'] as String,
      notes: row['notes'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['createdAt'] as int),
      dueAt: row['dueAt'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row['dueAt'] as int),
      reminderAt: row['reminderAt'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row['reminderAt'] as int),
      isDone: (row['isDone'] as int) == 1,
      priority: Priority.values[(row['priority'] as int)],
      tags: row['tags'] == null
          ? []
          : List<String>.from(jsonDecode(row['tags'] as String) as List),
      projectId: row['projectId'] as String?,
      repeat: RepeatRule.values[(row['repeatRule'] as int)],
      imagePath: row['imagePath'] as String?,
    );
  }

  Map<String, Object?> _toRow(Task t) {
    return {
      'id': t.id,
      'title': t.title,
      'notes': t.notes,
      'createdAt': t.createdAt.millisecondsSinceEpoch,
      'dueAt': t.dueAt?.millisecondsSinceEpoch,
      'reminderAt': t.reminderAt?.millisecondsSinceEpoch,
      'isDone': t.isDone ? 1 : 0,
      'priority': t.priority.index,
      'tags': jsonEncode(t.tags),
      'projectId': t.projectId,
      'repeatRule': t.repeat.index,
      'imagePath': t.imagePath,
    };
  }

  Future<List<Task>> getAll() async {
    final db = await _db;
    final rows = await db.query('tasks');
    return rows.map(_fromRow).toList();
  }

  Future<void> upsert(Task t) async {
    final db = await _db;
    await db.insert(
      'tasks',
      _toRow(t),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> delete(String id) async {
    final db = await _db;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
}
