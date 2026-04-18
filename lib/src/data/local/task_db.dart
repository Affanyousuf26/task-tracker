import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../domain/entities/task.dart';

class TaskDatabase {
  TaskDatabase._();

  static final TaskDatabase instance = TaskDatabase._();

  Database? _db;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, 'tasks.db');
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            due_at INTEGER,
            priority INTEGER NOT NULL,
            status INTEGER NOT NULL,
            tags TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL,
            reminder_minutes TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  Stream<List<Task>> watchAll() async* {
    yield await getAll();
    await for (final _ in _changes.stream) {
      yield await getAll();
    }
  }

  Future<List<Task>> getAll() async {
    final db = await database;
    final rows = await db.query('tasks', orderBy: 'due_at IS NULL, due_at ASC, created_at DESC');
    return rows.map(_fromMap).toList();
  }

  Future<int> insert(Task task) async {
    final db = await database;
    final id = await db.insert('tasks', _toMap(task));
    _changes.add(null);
    return id;
  }

  Future<void> update(Task task) async {
    final db = await database;
    await db.update('tasks', _toMap(task), where: 'id = ?', whereArgs: [task.id]);
    _changes.add(null);
  }

  Future<void> delete(int id) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    _changes.add(null);
  }

  Map<String, Object?> _toMap(Task task) {
    return {
      'id': task.id,
      'title': task.title,
      'description': task.description,
      'due_at': task.dueAt?.millisecondsSinceEpoch,
      'priority': task.priority.index,
      'status': task.status.index,
      'tags': task.tags.join(','),
      'created_at': task.createdAt.millisecondsSinceEpoch,
      'updated_at': task.updatedAt.millisecondsSinceEpoch,
      'reminder_minutes': task.reminderMinutes.join(','),
    };
  }

  Task _fromMap(Map<String, Object?> map) {
    final dueAtMs = map['due_at'] as int?;
    final tagsRaw = (map['tags'] as String?) ?? '';
    final reminderRaw = (map['reminder_minutes'] as String?) ?? '';
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      dueAt: dueAtMs == null ? null : DateTime.fromMillisecondsSinceEpoch(dueAtMs),
      priority: TaskPriority.values[(map['priority'] as int?) ?? 0],
      status: TaskStatus.values[(map['status'] as int?) ?? 0],
      tags: tagsRaw.isEmpty ? [] : tagsRaw.split(',').where((e) => e.trim().isNotEmpty).toList(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int? ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int? ?? 0),
      reminderMinutes: reminderRaw.isEmpty
          ? const []
          : reminderRaw.split(',').map((e) => int.tryParse(e.trim()) ?? 0).where((e) => e > 0).toList(),
    );
  }
}
