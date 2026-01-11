import 'package:task_manager/data/remote/task_model.dart' show TaskDto;


abstract class TaskEvent {}

// Load all tasks
class LoadTasks extends TaskEvent {}

// Add a new task
class AddTask extends TaskEvent {
  final String title;
  AddTask(this.title);
}

// Toggle task completion
class ToggleTask extends TaskEvent {
  final TaskDto task;
  ToggleTask(this.task);
}

// Delete a task by id
class DeleteTask extends TaskEvent {
  final int id;
  DeleteTask(this.id);
}

// Search tasks
class SearchTasks extends TaskEvent {
  final String query;
  SearchTasks(this.query);
}
