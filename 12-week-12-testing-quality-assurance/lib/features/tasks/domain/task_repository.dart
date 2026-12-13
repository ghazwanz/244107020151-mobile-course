import 'task.dart';

abstract interface class TaskRepository {
  Future<List<Task>> getTasks();

  Future<void> saveTask(Task task);
}
