import 'package:task_manager/data/remote/task_model.dart';

abstract class TaskState {}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<TaskDto> tasks;

  TaskLoaded(this.tasks);
}
class TaskError extends TaskState {
  final String message;

  TaskError(this.message);
}

