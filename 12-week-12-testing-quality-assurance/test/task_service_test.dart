import 'package:flutter_test/flutter_test.dart';
import 'package:week12_testing_quality_assurance/features/tasks/domain/task.dart';
import 'package:week12_testing_quality_assurance/features/tasks/domain/task_service.dart';

import 'support/fake_task_repository.dart';

void main() {
  group('TaskService dengan fake repository', () {
    test('mengembalikan data sukses dari repository', () async {
      // Arrange
      final repository = FakeTaskRepository(
        tasks: const [Task(id: '1', title: 'Baca materi')],
      );
      final service = TaskService(repository: repository);

      // Act
      final tasks = await service.loadTasks();

      // Assert
      expect(tasks, hasLength(1));
      expect(tasks.single.title, 'Baca materi');
    });

    test('menambah tugas valid dan menyimpannya', () async {
      // Arrange
      final repository = FakeTaskRepository();
      final service = TaskService(
        repository: repository,
        idGenerator: () => 'task-1',
      );

      // Act
      final task = await service.addTask('  Olahraga pagi  ');

      // Assert
      expect(task.id, 'task-1');
      expect(task.title, 'Olahraga pagi');
      expect(repository.saveCalls, 1);
      expect(repository.tasks.single.title, 'Olahraga pagi');
    });

    test('judul tidak valid tidak menyentuh repository', () async {
      // Arrange
      final repository = FakeTaskRepository();
      final service = TaskService(repository: repository);

      // Act & Assert
      await expectLater(
        service.addTask('   '),
        throwsA(isA<InvalidTaskTitleException>()),
      );
      expect(repository.saveCalls, 0);
    });

    test('error load diteruskan, bukan diubah menjadi daftar kosong', () async {
      // Arrange
      final repository = FakeTaskRepository(error: Exception('db rusak'));
      final service = TaskService(repository: repository);

      // Act & Assert
      await expectLater(
        service.loadTasks(),
        throwsA(isA<Exception>()),
      );
    });

    test('error simpan diteruskan ke pemanggil', () async {
      // Arrange
      final repository = FakeTaskRepository(error: Exception('disk penuh'));
      final service = TaskService(repository: repository);

      // Act & Assert
      await expectLater(
        service.addTask('Tugas baru'),
        throwsA(isA<Exception>()),
      );
    });

    test('toggle membalik status selesai dan menyimpan perubahan', () async {
      // Arrange
      final repository = FakeTaskRepository(
        tasks: const [Task(id: '1', title: 'Baca materi')],
      );
      final service = TaskService(repository: repository);

      // Act
      final updated = await service.toggleTask(repository.tasks.single);

      // Assert
      expect(updated.done, isTrue);
      expect(repository.tasks.single.done, isTrue);
    });
  });
}
