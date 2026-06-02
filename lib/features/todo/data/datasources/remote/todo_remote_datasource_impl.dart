import 'package:dio/dio.dart';
import '../../../../../core/error/api_exception.dart';
import '../../models/todo_model.dart';
import 'todo_remote_datasource.dart';

class TodoRemoteDataSourceImpl implements TodoRemoteDataSource {
  final Dio dio;
  const TodoRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<TodoModel>> getTodoList() async {
    try {
      final response = await dio.get('/todo');
      final List<dynamic> todoList = response.data;

      return todoList.map((json) => TodoModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw ApiException(
        message: e.response?.data?['message'] ?? 'Failed to fetch todo list',
        statusCode: e.response?.statusCode,
        error: e,
      );
    }
  }

  @override
  Future<TodoModel> getTodoById(String id) async {
    try {
      final response = await dio.get('/todo/$id');

      return TodoModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(
        message: e.response?.data?['message'] ?? 'Failed to fetch todo',
        statusCode: e.response?.statusCode,
        error: e,
      );
    }
  }

  @override
  Future<TodoModel> createTodo({required String title, String? description, DateTime? dueDate}) async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final data = <String, dynamic>{
        'title': title,
        'isCompleted': false,
        'dueDate': dueDate != null ? dueDate.millisecondsSinceEpoch ~/ 1000 : 0,
        'createdAt': now,
        'updatedAt': now,
      };
      if (description != null && description.isNotEmpty) {
        data['description'] = description;
      }
      final response = await dio.post('/todo', data: data);

      return TodoModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(
        message: e.response?.data?['message'] ?? 'Failed to create todo',
        statusCode: e.response?.statusCode,
        error: e,
      );
    }
  }

  @override
  Future<TodoModel> updateTodo(
    String id, {
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? dueDate,
    bool updateDueDate = false,
  }) async {
    try {
      final data = <String, dynamic>{'updatedAt': DateTime.now().millisecondsSinceEpoch ~/ 1000};
      if (title != null) data['title'] = title;
      if (description != null) data['description'] = description;
      if (isCompleted != null) data['isCompleted'] = isCompleted;
      if (updateDueDate) {
        data['dueDate'] = dueDate != null ? dueDate.millisecondsSinceEpoch ~/ 1000 : 0;
      }

      final response = await dio.put('/todo/$id', data: data);

      return TodoModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(
        message: e.response?.data?['message'] ?? 'Failed to update todo',
        statusCode: e.response?.statusCode,
        error: e,
      );
    }
  }

  @override
  Future<void> deleteTodo(String id) async {
    try {
      await dio.delete('/todo/$id');
    } on DioException catch (e) {
      throw ApiException(
        message: e.response?.data?['message'] ?? 'Failed to delete todo',
        statusCode: e.response?.statusCode,
        error: e,
      );
    }
  }
}
