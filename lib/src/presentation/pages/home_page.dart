import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../domain/entities/task.dart';
import '../providers/task_providers.dart';
import '../widgets/filter_chips.dart';
import '../widgets/task_form_sheet.dart';
import '../widgets/task_tile.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final Set<String> _shownInAppReminderKeys = <String>{};
  Timer? _reminderTimer;

  @override
  void initState() {
    super.initState();
    _reminderTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      final tasks = ref.read(tasksStreamProvider).valueOrNull;
      if (tasks != null) {
        _showDueInAppReminders(tasks);
      }
    });
  }

  @override
  void dispose() {
    _reminderTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasksValue = ref.watch(filteredTasksProvider);
    final tasksValue = ref.watch(tasksStreamProvider);
    tasksValue.whenData((tasks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showDueInAppReminders(tasks);
      });
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Task Tracker')),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            _Header(tasksValue: tasksValue),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search tasks, tags, notes',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) =>
                    ref.read(searchQueryProvider.notifier).state = value,
              ),
            ),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: FilterChips(),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filteredTasksValue.when(
                data: (tasks) {
                  if (tasks.isEmpty) {
                    return const Center(child: Text('No tasks yet. Add one!'));
                  }
                  return ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return TaskTile(
                        task: task,
                        onToggle: () =>
                            ref.read(taskActionsProvider).toggleStatus(task),
                        onEdit: () => _openForm(context, ref, initial: task),
                        onDelete: () => _confirmDelete(context, ref, task),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(child: Text('Error: $err')),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
    );
  }

  void _openForm(BuildContext context, WidgetRef ref, {Task? initial}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: appSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => TaskFormSheet(
        initial: initial,
        onSave: (task) async {
          final actions = ref.read(taskActionsProvider);
          if (task.id == null) {
            await actions.addTask(task);
          } else {
            await actions.updateTask(task);
          }
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('"${task.title}" will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && task.id != null) {
      await ref.read(taskActionsProvider).deleteTask(task.id!);
    }
  }

  void _showDueInAppReminders(List<Task> tasks) {
    if (!mounted) return;
    final now = DateTime.now();
    for (final task in tasks) {
      if (task.id == null ||
          task.dueAt == null ||
          task.status == TaskStatus.completed) {
        continue;
      }

      final dueAt = task.dueAt!;
      final reminderMinutes = <int>{...task.reminderMinutes, 10, 0}.toList();
      for (final minutes in reminderMinutes) {
        final reminderAt = dueAt.subtract(Duration(minutes: minutes));
        if (now.isBefore(reminderAt) ||
            now.difference(reminderAt) > const Duration(minutes: 1)) {
          continue;
        }

        final key = '${task.id}:$minutes:${dueAt.millisecondsSinceEpoch}';
        if (!_shownInAppReminderKeys.add(key)) continue;
        final message = minutes == 0
            ? '${task.title} is due now'
            : '${task.title} is due in ${_formatReminderMinutes(minutes)}';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            action: SnackBarAction(
              label: 'Open',
              onPressed: () => _openForm(context, ref, initial: task),
            ),
          ),
        );
      }
    }
  }

  String _formatReminderMinutes(int minutes) {
    if (minutes >= 1440) {
      final days = (minutes / 1440).round();
      return '$days day${days == 1 ? '' : 's'}';
    }
    if (minutes >= 60) {
      final hours = (minutes / 60).round();
      return '$hours hour${hours == 1 ? '' : 's'}';
    }
    return '$minutes min';
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.tasksValue});

  final AsyncValue<List<Task>> tasksValue;

  @override
  Widget build(BuildContext context) {
    return _HeaderContent(tasksValue: tasksValue);
  }
}

class _HeaderContent extends ConsumerWidget {
  const _HeaderContent({required this.tasksValue});

  final AsyncValue<List<Task>> tasksValue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(clockProvider);
    return tasksValue.when(
      data: (tasks) {
        final pending = tasks
            .where((t) => t.status == TaskStatus.pending)
            .length;
        final overdue = tasks
            .where(
              (t) =>
                  t.status == TaskStatus.pending &&
                  t.dueAt != null &&
                  t.dueAt!.isBefore(DateTime.now()),
            )
            .length;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: appSurfaceAlt,
              border: Border.all(color: appBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Today',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$pending pending tasks',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: overdue > 0 ? const Color(0xFFEF4444) : brandPurple,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    overdue > 0 ? '$overdue overdue' : 'On track',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}
