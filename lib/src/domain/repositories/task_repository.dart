import '../entities/task.dart';

abstract class TaskRepository {
  Stream<List<Task>> watchAll();
  Future<List<Task>> getAll();
  Future<int> insert(Task task);
  Future<void> update(Task task);
  Future<void> delete(int id);
}
