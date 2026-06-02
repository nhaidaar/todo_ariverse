import '../entities/todo_entity.dart';

abstract class TodoRepository {
  Future<List<TodoEntity>> getTodoList();
  Future<TodoEntity> getTodoById(String id);
  Future<TodoEntity> createTodo({required String title, String? description, DateTime? dueDate});
  Future<TodoEntity> updateTodo(
    String id, {
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? dueDate,
    bool updateDueDate = false,
  });
  Future<void> deleteTodo(String id);
}
