import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week12_testing_quality_assurance/features/tasks/domain/task.dart';
import 'package:week12_testing_quality_assurance/features/tasks/domain/task_repository.dart';
import 'package:week12_testing_quality_assurance/features/tasks/domain/task_service.dart';
import 'package:week12_testing_quality_assurance/features/tasks/presentation/task_page.dart';

import 'support/fake_task_repository.dart';

class DelayedTaskRepository implements TaskRepository {
  final Completer<List<Task>> completer = Completer<List<Task>>();

  @override
  Future<List<Task>> getTasks() => completer.future;

  @override
  Future<void> saveTask(Task task) async {}
}

Widget appWith(TaskService service) {
  return MaterialApp(home: TaskPage(service: service));
}

void main() {
  testWidgets('menampilkan judul halaman dan empty state', (tester) async {
    final service = TaskService(repository: FakeTaskRepository());

    await tester.pumpWidget(appWith(service));
    await tester.pumpAndSettle();

    expect(find.text('Daftar tugas'), findsOneWidget);
    expect(find.byKey(const Key('task-empty-state')), findsOneWidget);
    expect(find.text('0 tugas aktif'), findsOneWidget);
  });

  testWidgets('loading tampil saat data belum selesai dimuat', (tester) async {
    final repository = DelayedTaskRepository();
    final service = TaskService(repository: repository);

    await tester.pumpWidget(appWith(service));
    await tester.pump();

    expect(find.byKey(const Key('task-loading')), findsOneWidget);

    repository.completer.complete(const []);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('task-loading')), findsNothing);
    expect(find.byKey(const Key('task-empty-state')), findsOneWidget);
  });

  testWidgets('menambah tugas lewat field dan tombol simpan', (tester) async {
    final service = TaskService(repository: FakeTaskRepository());

    await tester.pumpWidget(appWith(service));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('task-title-field')),
      'Baca materi testing',
    );
    await tester.tap(find.byKey(const Key('save-task-button')));
    await tester.pumpAndSettle();

    expect(find.text('Baca materi testing'), findsOneWidget);
    expect(find.text('1 tugas aktif'), findsOneWidget);
    expect(find.byKey(const Key('task-empty-state')), findsNothing);
  });

  testWidgets('input hanya spasi menampilkan pesan validasi', (tester) async {
    final service = TaskService(repository: FakeTaskRepository());

    await tester.pumpWidget(appWith(service));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('task-title-field')),
      '   ',
    );
    await tester.tap(find.byKey(const Key('save-task-button')));
    await tester.pump();

    expect(find.text('Judul tugas wajib diisi'), findsOneWidget);
    expect(find.byKey(const Key('task-empty-state')), findsOneWidget);
  });

  testWidgets('error repository menampilkan pesan error', (tester) async {
    final service = TaskService(
      repository: FakeTaskRepository(error: Exception('db rusak')),
    );

    await tester.pumpWidget(appWith(service));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('task-error')), findsOneWidget);
    expect(find.text('Gagal memuat tugas. Coba lagi.'), findsOneWidget);
  });

  testWidgets('menyelesaikan tugas mengubah jumlah tugas aktif',
      (tester) async {
    final service = TaskService(
      repository: FakeTaskRepository(
        tasks: const [Task(id: '1', title: 'Olahraga pagi')],
      ),
    );

    await tester.pumpWidget(appWith(service));
    await tester.pumpAndSettle();

    expect(find.text('1 tugas aktif'), findsOneWidget);

    await tester.tap(find.byKey(const Key('task-item-1')));
    await tester.pumpAndSettle();

    expect(find.text('Olahraga pagi'), findsOneWidget);
    expect(find.text('0 tugas aktif'), findsOneWidget);
  });
}
