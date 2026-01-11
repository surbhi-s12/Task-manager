import 'package:realm/realm.dart';
import 'package:task_manager/data/local/task.dart' show Task;
import 'package:task_manager/data/mapping_extension.dart';
import 'package:task_manager/data/remote/task_model.dart' show TaskDto;
import 'package:task_manager/data/service/api_service.dart' show TaskApi;
import 'package:task_manager/domain/task_repository.dart' show TaskRepository;

class RealmTaskRepository implements TaskRepository {
  final Realm _realm;
  final TaskApi _api;

  RealmTaskRepository(this._realm, this._api);

  // ---------------- CRUD Operations ----------------

  @override
  Future<void> addTask(TaskDto taskDto) async {
    final task = TaskDtoRealmMapping(taskDto).toRealm(); // mark unsynced
    _realm.write(() => _realm.add<Task>(task, update: true));

    // Try syncing with API
    try {
      await _api.add(taskDto);
      _realm.write(() => task.isSynced = true); // mark synced
    } catch (_) {
      // Keep isSynced=false, retry later
    }
  }

  @override
  Future<void> updateTask(TaskDto taskDto) async {
    final task = _realm.find<Task>(taskDto.id);
    if (task != null) {
      _realm.write(() {
        task.title = taskDto.title;
        task.completed = taskDto.completed;
        task.isSynced = false; // mark unsynced
      });

      try {
        await _api.update(taskDto);
        _realm.write(() => task.isSynced = true);
      } catch (_) {
        // Failed to sync, keep isSynced=false
      }
    }
  }

  @override
  Future<void> deleteTask(int id) async {
    final task = _realm.find<Task>(id);
    if (task != null) {
      _realm.write(() => _realm.delete(task));

      try {
        await _api.delete(id);
      } catch (_) {
        // Failed to sync delete; optionally store a "pending delete" list
      }
    }
  }

  @override
  Future<List<TaskDto>> getAllTasks() async {
    final tasks = _realm.all<Task>();
    return tasks.map((t) => t.toDto()).toList();
  }

  @override
  Stream<List<TaskDto>> watchAllTasks() {
    final tasks = _realm.all<Task>();
    return tasks.changes.map((changes) =>
        changes.results.map((t) => t.toDto()).toList());
  }

  // ---------------- Optional Sync Method ----------------

//   /// Syncs all unsynced tasks with the API
//   Future<void> syncPendingTasks() async {
//     final unsynced = _realm.all<Task>().where((t) => !t.isSynced);
//     for (final task in unsynced) {
//       final dto = task.toDto();
//       try {
//         if (_realm.contains(task)) {
//           await _api.update(dto);
//         } else {
//           await _api.add(dto);
//         }
//         _realm.write(() => task.isSynced = true);
//       } catch (_) {
//         // ignore, retry later
//       }
//     }
//   }
 }
