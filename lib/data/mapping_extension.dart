import 'package:task_manager/data/local/task.dart';
import 'package:task_manager/data/remote/task_model.dart';


extension TaskX on TaskDto {
  Task toRealm({bool synced = true}) =>
      Task(id, title, completed);
}
extension TaskEntityMapping on Task {
  TaskDto toDto() {
    return TaskDto(
      id: id,
      title: title,
      completed: completed,
    );
  }
}

extension TaskDtoRealmMapping on TaskDto {
  /// Converts a TaskDto into a Realm Task object
  Task toRealm({bool synced = true}) {
    return Task(
      id,
      title,
      completed,
      isSynced: synced,
    );
  }
}