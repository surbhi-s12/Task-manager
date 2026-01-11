import 'package:task_manager/data/remote/task_model.dart' show TaskDto;

abstract class TaskRepository {
  Future<void> addTask(TaskDto task);
  Future<void> updateTask(TaskDto task);
  Future<void> deleteTask(int id);
  Future<List<TaskDto>> getAllTasks();
  Stream<List<TaskDto>> watchAllTasks();
}