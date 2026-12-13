import 'package:week12_testing_quality_assurance/features/tasks/domain/task.dart';
import 'package:week12_testing_quality_assurance/features/tasks/domain/task_repository.dart';

class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository({
    List<Task> tasks = const [],
    this.error,
  }) : tasks = [...tasks];

  final List<Task> tasks;
  Object? error;
  int saveCalls = 0;

  @override
  Future<List<Task>> getTasks() async {
    if (error != null) {
      throw error!;
    }
    return List<Task>.unmodifiable(tasks);
  }

  @override
  Future<void> saveTask(Task task) async {
    saveCalls++;
    if (error != null) {
      throw error!;
    }
    final index = tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) {
      tasks.add(task);
    } else {
      tasks[index] = task;
    }
  }
}
