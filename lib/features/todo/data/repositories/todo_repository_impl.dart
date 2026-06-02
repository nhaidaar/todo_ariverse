import '../../domain/entities/todo_entity.dart';
import '../../domain/repositories/todo_repository.dart';
import '../datasources/remote/todo_remote_datasource.dart';
import '../models/todo_model.dart';

class TodoRepositoryImpl implements TodoRepository {
  final TodoRemoteDataSource remoteDataSource;
  const TodoRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<TodoEntity>> getTodoList() async {
    final models = await remoteDataSource.getTodoList();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<TodoEntity> getTodoById(String id) async {
    final model = await remoteDataSource.getTodoById(id);
    return model.toEntity();
  }

  @override
  Future<TodoEntity> createTodo({required String title, String? description, DateTime? dueDate}) async {
    final model = await remoteDataSource.createTodo(title: title, description: description, dueDate: dueDate);
    return model.toEntity();
  }

  @override
  Future<TodoEntity> updateTodo(
    String id, {
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? dueDate,
    bool updateDueDate = false,
  }) async {
    final model = await remoteDataSource.updateTodo(
      id,
      title: title,
      description: description,
      isCompleted: isCompleted,
      dueDate: dueDate,
      updateDueDate: updateDueDate,
    );
    return model.toEntity();
  }

  @override
  Future<void> deleteTodo(String id) async {
    await remoteDataSource.deleteTodo(id);
  }
}
