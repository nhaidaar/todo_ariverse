import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/error/api_exception.dart';
import '../../domain/entities/todo_entity.dart';
import 'todo_providers.dart';
import 'todo_state.dart';

class TodoNotifier extends Notifier<TodoState> {
  List<TodoEntity> todoList = [];

  @override
  TodoState build() {
    return const TodoState.initial();
  }

  Future<void> getTodoList() async {
    state = const TodoState.loading();
    try {
      final repository = ref.read(todoRepositoryProvider);
      todoList = await repository.getTodoList();
      state = TodoState.loaded(todoList);
    } on ApiException catch (e) {
      state = TodoState.error(e.message);
    } catch (e) {
      state = TodoState.error('An unexpected error occurred');
    }
  }

  Future<void> createTodo({required String title, required String description, required DateTime dueDate}) async {
    try {
      final repository = ref.read(todoRepositoryProvider);
      final newTodo = await repository.createTodo(title: title, description: description, dueDate: dueDate);
      todoList = [newTodo, ...todoList];
      state = TodoState.loaded(todoList);
    } on ApiException catch (e) {
      state = TodoState.error(e.message);
    } catch (e) {
      state = TodoState.error('Failed to create todo');
    }
  }

  Future<void> updateTodo(String id, {String? title, String? description, bool? isCompleted, DateTime? dueDate}) async {
    try {
      final repository = ref.read(todoRepositoryProvider);
      final updatedTodo = await repository.updateTodo(
        id,
        title: title,
        description: description,
        isCompleted: isCompleted,
        dueDate: dueDate,
      );
      todoList = todoList.map((t) => t.id == id ? updatedTodo : t).toList();
      state = TodoState.loaded(todoList);
    } on ApiException catch (e) {
      state = TodoState.error(e.message);
    } catch (e) {
      state = TodoState.error('Failed to update todo');
    }
  }

  Future<void> toggleTodoStatus(String id, bool isCompleted) async {
    await updateTodo(id, isCompleted: isCompleted);
  }

  Future<void> deleteTodo(String id) async {
    try {
      final repository = ref.read(todoRepositoryProvider);
      await repository.deleteTodo(id);
      todoList = todoList.where((t) => t.id != id).toList();
      state = TodoState.loaded(todoList);
    } on ApiException catch (e) {
      state = TodoState.error(e.message);
    } catch (e) {
      state = TodoState.error('Failed to delete todo');
    }
  }
}

final todoNotifierProvider = NotifierProvider<TodoNotifier, TodoState>(TodoNotifier.new);
