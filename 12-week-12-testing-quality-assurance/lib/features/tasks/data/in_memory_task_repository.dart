import '../domain/task.dart';
import '../domain/task_repository.dart';

class InMemoryTaskRepository implements TaskRepository {
  InMemoryTaskRepository({List<Task> seed = const []}) : _tasks = [...seed];

  final List<Task> _tasks;

  @override
  Future<List<Task>> getTasks() async => List<Task>.unmodifiable(_tasks);

  @override
  Future<void> saveTask(Task task) async {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) {
      _tasks.add(task);
    } else {
      _tasks[index] = task;
    }
  }
}
