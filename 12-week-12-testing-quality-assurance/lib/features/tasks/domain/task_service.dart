import 'task.dart';
import 'task_repository.dart';
import 'validate_task_title.dart';

class InvalidTaskTitleException implements Exception {
  const InvalidTaskTitleException(this.message);

  final String message;

  @override
  String toString() => message;
}

class TaskService {
  TaskService({
    required TaskRepository repository,
    String Function()? idGenerator,
  })  : _repository = repository,
        _idGenerator = idGenerator ?? _timestampId;

  final TaskRepository _repository;
  final String Function() _idGenerator;

  static String _timestampId() =>
      DateTime.now().microsecondsSinceEpoch.toString();

  Future<List<Task>> loadTasks() => _repository.getTasks();

  Future<Task> addTask(String title) async {
    final error = validateTaskTitle(title);
    if (error != null) {
      throw InvalidTaskTitleException(error);
    }
    final task = Task(id: _idGenerator(), title: title.trim());
    await _repository.saveTask(task);
    return task;
  }

  Future<Task> toggleTask(Task task) async {
    final updated = task.copyWith(done: !task.done);
    await _repository.saveTask(updated);
    return updated;
  }
}
