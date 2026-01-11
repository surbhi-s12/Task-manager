import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/data/task_repoitory_impl.dart'
    show RealmTaskRepository;
import 'package:task_manager/presentation/task_management/add_task_bottom_sheet.dart'
    show CustomBottomSheet;
import 'package:task_manager/presentation/task_management/bloc/task_bloc.dart'
    show TaskBloc;
import 'package:task_manager/presentation/task_management/bloc/task_event.dart'
    show AddTask, LoadTasks, SearchTasks, ToggleTask, DeleteTask;
import 'package:task_manager/presentation/task_management/bloc/task_state.dart'
    show TaskState, TaskLoading, TaskLoaded, TaskError;
import 'package:task_manager/presentation/widgets/task_appbar.dart'
    show TaskAppbar;
import 'package:task_manager/presentation/widgets/task_textfield.dart'
    show TaskTextField;
import 'package:task_manager/resources/strings.dart';
// your RealmTaskRepository

class TaskPage extends StatelessWidget {
  const TaskPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          TaskBloc(repository: context.read<RealmTaskRepository>())
            ..add(LoadTasks()),
      child: const TaskView(),
    );
  }
}

class TaskView extends StatefulWidget {
  const TaskView({super.key});

  @override
  State<TaskView> createState() => _TaskViewState();
}

class _TaskViewState extends State<TaskView> {
  final TextEditingController _taskController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _taskController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TaskAppbar(title: AppStrings.title, centerTitle: true),
      body: Column(
        children: [
          _buildSearchField(context),
          const SizedBox(height: 10),
          Expanded(child: _buildTaskList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          CustomBottomSheet.show(
            context,
            controller: _taskController,
            onSubmitted: () {
              final title = _taskController.text.trim();
              if (title.isNotEmpty) {
                context.read<TaskBloc>().add(AddTask(title));
                _taskController.clear();
                Navigator.pop(context);
              }
            },
          ); // Call the bottom sheet here
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TaskTextField(
        controller: _searchController,
        hintText: AppStrings.search,
        onChanged: (query) {
          if (query.isEmpty) {
            context.read<TaskBloc>().add(LoadTasks());
          } else {
            context.read<TaskBloc>().add(SearchTasks(query));
          }
        },
      ),
    );
  }


  Widget _buildTaskList() {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        if (state is TaskLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is TaskLoaded) {
          final tasks = state.tasks;

          if (tasks.isEmpty) {
            return Center(child: Text(AppStrings.noTask));
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<TaskBloc>().add(LoadTasks());
              await Future.delayed(const Duration(milliseconds: 300));
            },
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: tasks.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final task = tasks[index];
                return ListTile(
                  leading: Checkbox(
                    value: task.completed,
                    onChanged: (_) {
                      context.read<TaskBloc>().add(ToggleTask(task));
                    },
                  ),
                  title: Text(
                    task.title,
                    style: TextStyle(
                      decoration: task.completed
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      context.read<TaskBloc>().add(DeleteTask(task.id));
                    },
                  ),
                );
              },
            ),
          );
        } else if (state is TaskError) {
          return Center(child: Text(state.message));
        } else {
          return const SizedBox();
        }
      },
    );
  }
}
