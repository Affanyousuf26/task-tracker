import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants.dart';
import '../../domain/entities/task.dart';

class TaskFormSheet extends StatefulWidget {
  const TaskFormSheet({super.key, this.initial, required this.onSave});

  final Task? initial;
  final void Function(Task task) onSave;

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _tagsController;
  DateTime? _dueAt;
  TaskPriority _priority = TaskPriority.medium;
  TaskStatus _status = TaskStatus.pending;
  final List<int> _reminderOptions = const [1440, 120, 60, 15];
  late List<int> _selectedReminders;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _titleController = TextEditingController(text: initial?.title ?? '');
    _descriptionController = TextEditingController(
      text: initial?.description ?? '',
    );
    _tagsController = TextEditingController(
      text: initial?.tags.join(', ') ?? '',
    );
    _dueAt = initial?.dueAt;
    _priority = initial?.priority ?? TaskPriority.medium;
    _status = initial?.status ?? TaskStatus.pending;
    _selectedReminders = List<int>.from(initial?.reminderMinutes ?? [60, 15]);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _dueAt ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 3650)),
    );
    if (date == null) return;
    if (!mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _dueAt == null
          ? TimeOfDay.now()
          : TimeOfDay.fromDateTime(_dueAt!),
    );
    if (time == null) return;
    setState(() {
      _dueAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    final now = DateTime.now();
    final tags = _tagsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final base = widget.initial;
    final task = Task(
      id: base?.id,
      title: title,
      description: _descriptionController.text.trim(),
      dueAt: _dueAt,
      priority: _priority,
      status: _status,
      tags: tags,
      createdAt: base?.createdAt ?? now,
      updatedAt: now,
      reminderMinutes: _selectedReminders,
    );

    widget.onSave(task);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.initial == null ? 'New Task' : 'Edit Task',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tagsController,
              decoration: const InputDecoration(
                labelText: 'Tags (comma separated)',
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Deadline',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: appSurfaceAlt,
                      border: Border.all(color: appBorder),
                    ),
                    child: Text(_formatDateTime(_dueAt)),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _pickDateTime,
                  child: const Text('Pick'),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => setState(() => _dueAt = null),
                  icon: const Icon(Icons.clear),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Status',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: TaskStatus.values.map((value) {
                return ChoiceChip(
                  label: Text(value.name.toUpperCase()),
                  selected: _status == value,
                  onSelected: (_) => setState(() => _status = value),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'Priority',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: TaskPriority.values.map((value) {
                return ChoiceChip(
                  label: Text(value.name.toUpperCase()),
                  selected: _priority == value,
                  onSelected: (_) => setState(() => _priority = value),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'Reminders',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _reminderOptions.map((minutes) {
                final selected = _selectedReminders.contains(minutes);
                return FilterChip(
                  label: Text(_formatMinutes(minutes)),
                  selected: selected,
                  onSelected: (value) {
                    setState(() {
                      if (value) {
                        _selectedReminders.add(minutes);
                      } else {
                        _selectedReminders.remove(minutes);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: brandPurple,
                ),
                child: const Text('Save Task'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatMinutes(int minutes) {
    if (minutes >= 1440) {
      return '${(minutes / 1440).round()} day';
    }
    if (minutes >= 60) {
      return '${(minutes / 60).round()} hr';
    }
    return '$minutes min';
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'No deadline';
    return DateFormat('EEE, MMM d HH:mm').format(dateTime);
  }
}
