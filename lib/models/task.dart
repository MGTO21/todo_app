import 'package:hive/hive.dart';

@HiveType(typeId: 1)
enum Priority {
  @HiveField(0)
  low,
  @HiveField(1)
  normal,
  @HiveField(2)
  high,
  @HiveField(3)
  urgent,
}

@HiveType(typeId: 2)
enum RepeatRule {
  @HiveField(0)
  none,
  @HiveField(1)
  daily,
  @HiveField(2)
  weekly,
  @HiveField(3)
  monthly,
}

@HiveType(typeId: 10)
class Task extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String? notes;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  DateTime? dueAt;

  @HiveField(5)
  DateTime? reminderAt;

  @HiveField(6)
  bool isDone;

  @HiveField(7)
  Priority priority;

  @HiveField(8)
  List<String> tags;

  @HiveField(9)
  String? projectId;

  @HiveField(11)
  RepeatRule repeat;

  // Not stored in Hive; used by SQLite repository only
  String? imagePath;

  Task({
    required this.id,
    required this.title,
    this.notes,
    required this.createdAt,
    this.dueAt,
    this.reminderAt,
    this.isDone = false,
    this.priority = Priority.normal,
    List<String>? tags,
    this.projectId,
    this.repeat = RepeatRule.none,
    this.imagePath,
  }) : tags = tags ?? [];

  Task copyWith({
    String? id,
    String? title,
    String? notes,
    DateTime? createdAt,
    DateTime? dueAt,
    DateTime? reminderAt,
    bool? isDone,
    Priority? priority,
    List<String>? tags,
    String? projectId,
    RepeatRule? repeat,
    String? imagePath,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      dueAt: dueAt ?? this.dueAt,
      reminderAt: reminderAt ?? this.reminderAt,
      isDone: isDone ?? this.isDone,
      priority: priority ?? this.priority,
      tags: tags ?? List.of(this.tags),
      projectId: projectId ?? this.projectId,
      repeat: repeat ?? this.repeat,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}
// Manual Hive adapters (no codegen needed)

class PriorityAdapter extends TypeAdapter<Priority> {
  @override
  final int typeId = 1;

  @override
  Priority read(BinaryReader reader) {
    final value = reader.readByte();
    switch (value) {
      case 0:
        return Priority.low;
      case 1:
        return Priority.normal;
      case 2:
        return Priority.high;
      case 3:
        return Priority.urgent;
      default:
        return Priority.normal;
    }
  }

  @override
  void write(BinaryWriter writer, Priority obj) {
    writer.writeByte(obj.index);
  }
}

class RepeatRuleAdapter extends TypeAdapter<RepeatRule> {
  @override
  final int typeId = 2;

  @override
  RepeatRule read(BinaryReader reader) {
    final value = reader.readByte();
    switch (value) {
      case 0:
        return RepeatRule.none;
      case 1:
        return RepeatRule.daily;
      case 2:
        return RepeatRule.weekly;
      case 3:
        return RepeatRule.monthly;
      default:
        return RepeatRule.none;
    }
  }

  @override
  void write(BinaryWriter writer, RepeatRule obj) {
    writer.writeByte(obj.index);
  }
}

class TaskAdapter extends TypeAdapter<Task> {
  @override
  final int typeId = 10;

  @override
  Task read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Task(
      id: fields[0] as String,
      title: fields[1] as String,
      notes: fields[2] as String?,
      createdAt: fields[3] as DateTime,
      dueAt: fields[4] as DateTime?,
      reminderAt: fields[5] as DateTime?,
      isDone: fields[6] as bool,
      priority: fields[7] as Priority,
      tags: (fields[8] as List).cast<String>(),
      projectId: fields[9] as String?,
      repeat: fields[11] as RepeatRule,
    );
  }

  @override
  void write(BinaryWriter writer, Task obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.notes)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.dueAt)
      ..writeByte(5)
      ..write(obj.reminderAt)
      ..writeByte(6)
      ..write(obj.isDone)
      ..writeByte(7)
      ..write(obj.priority)
      ..writeByte(8)
      ..write(obj.tags)
      ..writeByte(9)
      ..write(obj.projectId)
      ..writeByte(11)
      ..write(obj.repeat);
  }
}
