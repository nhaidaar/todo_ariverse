import '../../models/todo_model.dart';

abstract class TodoRemoteDataSource {
  Future<List<TodoModel>> getTodoList();
  Future<TodoModel> getTodoById(String id);
  Future<TodoModel> createTodo({required String title, required String description, required DateTime dueDate});
  Future<TodoModel> updateTodo(String id, {String? title, String? description, bool? isCompleted, DateTime? dueDate});
  Future<void> deleteTodo(String id);
}
