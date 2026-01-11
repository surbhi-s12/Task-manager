import 'package:dio/dio.dart';
import 'package:task_manager/data/remote/task_model.dart';

class TaskApi {
  static const _baseUrl = 'https://jsonplaceholder.typicode.com';
  final Dio _dio;

  TaskApi({Dio? dio})
      : _dio = dio ??
      Dio(
        BaseOptions(
          baseUrl: _baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: {'Content-Type': 'application/json'},
        ),
      );

  // ---------------- Helper ----------------

  Future<T> _handleRequest<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      if (e.response != null) {
        throw Exception(
            'Network error: ${e.response?.statusCode} ${e.response?.statusMessage}');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  // ---------------- API Methods ----------------

  Future<List<TaskDto>> fetchTodos() async {
    return _handleRequest(() async {
      final response = await _dio.get('/todos');
      if (response.statusCode == 200 && response.data is List) {
        return (response.data as List)
            .map((e) => TaskDto.fromJson(e))
            .toList();
      } else {
        throw Exception(
            'Failed to fetch todos: ${response.statusCode} ${response.statusMessage}');
      }
    });
  }

  Future<void> add(TaskDto task) async {
    return _handleRequest(() async {
      final response = await _dio.post('/todos', data: task.toJson());
      if (response.statusCode != 201) {
        throw Exception(
            'Failed to add task: ${response.statusCode} ${response.statusMessage}');
      }
    });
  }

  Future<void> update(TaskDto task) async {
    return _handleRequest(() async {
      final response =
      await _dio.patch('/todos/${task.id}', data: {'completed': task.completed});
      if (response.statusCode != 200) {
        throw Exception(
            'Failed to update task: ${response.statusCode} ${response.statusMessage}');
      }
    });
  }

  Future<void> delete(int id) async {
    return _handleRequest(() async {
      final response = await _dio.delete('/todos/$id');
      if (response.statusCode != 200) {
        throw Exception(
            'Failed to delete task: ${response.statusCode} ${response.statusMessage}');
      }
    });
  }
}
