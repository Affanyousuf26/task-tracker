import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/notifications/notification_service.dart';
import '../../data/local/task_db.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';

enum TaskFilter { all, pending, assigned, completed, overdue }

final taskFilterProvider = StateProvider<TaskFilter>((ref) => TaskFilter.all);
final searchQueryProvider = StateProvider<String>((ref) => '');

final taskDatabaseProvider = Provider<TaskDatabase>(
  (ref) => TaskDatabase.instance,
);
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(ref.watch(taskDatabaseProvider));
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService.instance;
});

final tasksStreamProvider = StreamProvider<List<Task>>((ref) {
  return ref.watch(taskRepositoryProvider).watchAll();
});

final clockProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream<DateTime>.periodic(
    const Duration(minutes: 1),
    (_) => DateTime.now(),
  );
});

final filteredTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final tasksValue = ref.watch(tasksStreamProvider);
  final filter = ref.watch(taskFilterProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase();
  ref.watch(clockProvider);
  return tasksValue.whenData((tasks) {
    final now = DateTime.now();
    final filtered = tasks.where((task) {
      final matchesQuery =
          query.isEmpty ||
          task.title.toLowerCase().contains(query) ||
          task.description.toLowerCase().contains(query) ||
          task.tags.any((tag) => tag.toLowerCase().contains(query));
      if (!matchesQuery) return false;
      switch (filter) {
        case TaskFilter.pending:
          return task.status == TaskStatus.pending;
        case TaskFilter.assigned:
          return task.status == TaskStatus.assigned;
        case TaskFilter.completed:
          return task.status == TaskStatus.completed;
        case TaskFilter.overdue:
          return task.status != TaskStatus.completed &&
              task.dueAt != null &&
              task.dueAt!.isBefore(now);
        case TaskFilter.all:
          return true;
      }
    }).toList();
    return filtered;
  });
});

class TaskActions {
  TaskActions(this._repo, this._notifications);

  final TaskRepository _repo;
  final NotificationService _notifications;

  Future<void> addTask(Task task) async {
    final id = await _repo.insert(task);
    await _notifications.scheduleTaskNotifications(task.copyWith(id: id));
  }

  Future<void> updateTask(Task task) async {
    if (task.id == null) return;
    await _repo.update(task);
    await _notifications.cancelTaskNotifications(task.id!);
    await _notifications.scheduleTaskNotifications(task);
  }

  Future<void> toggleStatus(Task task) async {
    if (task.id == null) return;
    final updated = task.copyWith(
      status: task.status == TaskStatus.completed
          ? TaskStatus.pending
          : TaskStatus.completed,
      updatedAt: DateTime.now(),
    );
    await _repo.update(updated);
    await _notifications.cancelTaskNotifications(task.id!);
    if (updated.status != TaskStatus.completed) {
      await _notifications.scheduleTaskNotifications(updated);
    }
  }

  Future<void> deleteTask(int id) async {
    await _repo.delete(id);
    await _notifications.cancelTaskNotifications(id);
  }

  Future<void> ensureDailySummary() async {
    await _notifications.scheduleDailySummary();
  }

  Future<void> rescheduleAll() async {
    final tasks = await _repo.getAll();
    for (final task in tasks) {
      if (task.id == null) continue;
      await _notifications.cancelTaskNotifications(task.id!);
      await _notifications.scheduleTaskNotifications(task);
    }
    await _notifications.scheduleDailySummary();
  }
}

final taskActionsProvider = Provider<TaskActions>((ref) {
  return TaskActions(
    ref.watch(taskRepositoryProvider),
    ref.watch(notificationServiceProvider),
  );
});
