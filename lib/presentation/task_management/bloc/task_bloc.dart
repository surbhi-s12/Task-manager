import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:task_manager/data/remote/task_model.dart' show TaskDto;
import 'package:task_manager/domain/task_repository.dart';
import 'package:task_manager/presentation/task_management/bloc/task_event.dart' show TaskEvent, LoadTasks, AddTask, ToggleTask, DeleteTask, SearchTasks;
import 'package:task_manager/presentation/task_management/bloc/task_state.dart' show TaskState, TaskInitial, TaskLoaded, TaskLoading, TaskError;


class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository repository;

  TaskBloc({required this.repository}) : super(TaskInitial()) {
    on<LoadTasks>(_onLoadTasks);
    on<AddTask>(_onAddTask);
    on<ToggleTask>(_onToggleTask);
    on<DeleteTask>(_onDeleteTask);
    on<SearchTasks>(_onSearchTasks);
  }

  Future<void> _onLoadTasks(
      LoadTasks event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      final tasks = await repository.getAllTasks();
      emit(TaskLoaded(tasks));
    } catch (e) {
      emit(TaskError('Failed to load tasks: $e'));
    }
  }


  Future<void> _onAddTask(AddTask event, Emitter<TaskState> emit) async {
    try {
      // Create new task
      final newTask = TaskDto(
        id: DateTime.now().millisecondsSinceEpoch,
        title: event.title,
        completed: false,
      );

      if (state is TaskLoaded) {
        final currentTasks = (state as TaskLoaded).tasks;
        emit(TaskLoaded([...currentTasks, newTask])); // new list
      } else {
        emit(TaskLoaded([newTask]));
      }

     await repository.addTask(newTask);
      final updatedTasks = await repository.getAllTasks();
      emit(TaskLoaded([...updatedTasks]));
    } catch (e) {
      emit(TaskError('Failed to add task: $e'));
    }
  }

  Future<void> _onToggleTask(
      ToggleTask event, Emitter<TaskState> emit) async {

    try {
      final toggledTask =
      event.task.copyWith(completed: !event.task.completed);

      await repository.updateTask(toggledTask);

      if (state is TaskLoaded) {
        final tasks = (state as TaskLoaded).tasks.map((t) {
          return t.id == toggledTask.id ? toggledTask : t;
        }).toList();
        emit(TaskLoaded(tasks));
      }
    } catch (e) {
      emit(TaskError('Failed to toggle task: $e'));
    }
  }

  Future<void> _onDeleteTask(
      DeleteTask event, Emitter<TaskState> emit) async {
    try {
      await repository.deleteTask(event.id);

      if (state is TaskLoaded) {
        final tasks = (state as TaskLoaded)
            .tasks
            .where((t) => t.id != event.id)
            .toList();
        emit(TaskLoaded(tasks));
      }
    } catch (e) {
      emit(TaskError('Failed to delete task: $e'));
    }
  }

  Future<void> _onSearchTasks(
      SearchTasks event, Emitter<TaskState> emit) async {
    if (state is TaskLoaded) {
      final tasks = (state as TaskLoaded)
          .tasks
          .where((t) =>
          t.title.toLowerCase().contains(event.query.toLowerCase()))
          .toList();
      emit(TaskLoaded(tasks));
    }
  }
}
