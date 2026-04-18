import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:task_tracking/src/core/theme.dart';
import 'package:task_tracking/src/domain/entities/task.dart';
import 'package:task_tracking/src/domain/repositories/task_repository.dart';
import 'package:task_tracking/src/presentation/pages/home_page.dart';
import 'package:task_tracking/src/presentation/providers/task_providers.dart';

class _FakeTaskRepository implements TaskRepository {
  @override
  Stream<List<Task>> watchAll() => Stream.value(const []);

  @override
  Future<List<Task>> getAll() async => const [];

  @override
  Future<int> insert(Task task) async => 1;

  @override
  Future<void> update(Task task) async {}

  @override
  Future<void> delete(int id) async {}
}

void main() {
  testWidgets('Home page shows empty state', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          taskRepositoryProvider.overrideWithValue(_FakeTaskRepository()),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const HomePage(),
        ),
      ),
    );

    await tester.pump();

    expect(find.text('Task Tracker'), findsOneWidget);
    expect(find.text('No tasks yet. Add one!'), findsOneWidget);
  });
}
