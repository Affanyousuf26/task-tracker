import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/task_providers.dart';

class FilterChips extends ConsumerWidget {
  const FilterChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(taskFilterProvider);
    return Wrap(
      spacing: 8,
      children: TaskFilter.values.map((value) {
        final selected = filter == value;
        return ChoiceChip(
          label: Text(value.name.toUpperCase()),
          selected: selected,
          onSelected: (_) => ref.read(taskFilterProvider.notifier).state = value,
        );
      }).toList(),
    );
  }
}
