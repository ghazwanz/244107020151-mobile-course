import 'package:flutter_test/flutter_test.dart';
import 'package:week12_testing_quality_assurance/features/tasks/data/in_memory_task_repository.dart';
import 'package:week12_testing_quality_assurance/features/tasks/domain/task.dart';

void main() {
  test('repository menyimpan dan mengembalikan tugas baru', () async {
    final repository = InMemoryTaskRepository();

    await repository.saveTask(const Task(id: '1', title: 'Baca materi'));
    final tasks = await repository.getTasks();

    expect(tasks, hasLength(1));
    expect(tasks.single.title, 'Baca materi');
  });

  test('saveTask dengan id sama memperbarui item, bukan menduplikasi',
      () async {
    final repository = InMemoryTaskRepository(
      seed: const [Task(id: '1', title: 'Lama')],
    );

    await repository.saveTask(const Task(id: '1', title: 'Baru', done: true));
    final tasks = await repository.getTasks();

    expect(tasks, hasLength(1));
    expect(tasks.single.title, 'Baru');
    expect(tasks.single.done, isTrue);
  });
}
