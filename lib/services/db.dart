import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static Database? _db;

  static Future<Database> instance() async {
    if (_db != null) return _db!;
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, 'appmy.db');
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            notes TEXT,
            createdAt INTEGER NOT NULL,
            dueAt INTEGER,
            reminderAt INTEGER,
            isDone INTEGER NOT NULL,
            priority INTEGER NOT NULL,
            tags TEXT,
            projectId TEXT,
            repeatRule INTEGER NOT NULL,
            imagePath TEXT
          )
        ''');
      },
    );
    return _db!;
  }
}
