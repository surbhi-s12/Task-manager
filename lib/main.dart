import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:realm/realm.dart';
import 'package:task_manager/presentation/task_management/bloc/task_bloc.dart';
import 'package:task_manager/presentation/task_management/manage_tasks.dart'
    show TaskPage;
import 'package:task_manager/resources/strings.dart' show AppStrings;

import 'data/local/task.dart';
import 'data/service/api_service.dart';
import 'data/task_repoitory_impl.dart' show RealmTaskRepository;

void main() {
  // Initialize Realm
  final config = Configuration.local([Task.schema]);
  final realm = Realm(config);

  // Initialize API
  final api = TaskApi();

  // Create repository
  final repository = RealmTaskRepository(realm, api);

  // Create TaskBloc
  final taskBloc = TaskBloc(repository: repository);

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<RealmTaskRepository>.value(value: repository),
        BlocProvider<TaskBloc>.value(value: taskBloc),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.title,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const TaskPage(),
      locale: Locale('en'),
    );
  }
}
