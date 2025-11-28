import 'package:hive_flutter/hive_flutter.dart';

class AppStorage {
  static Future<void> init() async {
    await Hive.initFlutter();
    // Keep only preferences in Hive; tasks will be persisted via SQLite (sqflite).
    await Hive.openBox('prefs');
  }
}
