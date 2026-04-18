import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../local/task_db.dart';

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._db);

  final TaskDatabase _db;

  @override
  Stream<List<Task>> watchAll() => _db.watchAll();

  @override
  Future<List<Task>> getAll() => _db.getAll();

  @override
  Future<int> insert(Task task) => _db.insert(task);

  @override
  Future<void> update(Task task) => _db.update(task);

  @override
  Future<void> delete(int id) => _db.delete(id);
}
