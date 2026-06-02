import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/error/api_exception.dart';
import '../../domain/entities/todo_entity.dart';
import 'todo_providers.dart';
import 'todo_state.dart';

class TodoNotifier extends Notifier<TodoState> {
  List<TodoEntity> todoList = [];

  @override
  TodoState build() {
    return const TodoState();
  }

  List<TodoEntity> sortTodoList(List<TodoEntity> todos) {
    return [...todos]..sort((a, b) {
      final aDueDate = a.dueDate;
      final bDueDate = b.dueDate;

      if (aDueDate == null && bDueDate == null) {
        return b.createdAt.compareTo(a.createdAt);
      }
      if (aDueDate == null) return 1;
      if (bDueDate == null) return -1;

      final dueDateComparison = aDueDate.compareTo(bDueDate);
      if (dueDateComparison != 0) return dueDateComparison;

      return b.createdAt.compareTo(a.createdAt);
    });
  }

  Future<void> getTodoList() async {
    state = state.copyWith(status: TodoStatus.loading, errorMessage: null);
    try {
      final repository = ref.read(todoRepositoryProvider);
      todoList = sortTodoList(await repository.getTodoList());
      state = state.copyWith(status: TodoStatus.loaded, todoList: todoList);
    } on ApiException catch (e) {
      state = state.copyWith(status: TodoStatus.error, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(status: TodoStatus.error, errorMessage: 'An unexpected error occurred');
    }
  }

  Future<void> createTodo({required String title, String? description, DateTime? dueDate}) async {
    state = state.copyWith(status: TodoStatus.loading, errorMessage: null, isFormSubmitting: true);
    try {
      final repository = ref.read(todoRepositoryProvider);
      final newTodo = await repository.createTodo(title: title, description: description, dueDate: dueDate);
      todoList = sortTodoList([newTodo, ...todoList]);
      state = state.copyWith(status: TodoStatus.loaded, todoList: todoList, errorMessage: null);
    } on ApiException catch (e) {
      state = state.copyWith(status: TodoStatus.error, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(status: TodoStatus.error, errorMessage: 'Failed to create todo');
    } finally {
      state = state.copyWith(isFormSubmitting: false);
    }
  }

  Future<void> updateTodo(
    String id, {
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? dueDate,
    bool updateDueDate = false,
  }) async {
    state = state.copyWith(
      status: TodoStatus.loading,
      errorMessage: null,
      isFormSubmitting: title != null || description != null || dueDate != null,
    );
    try {
      final repository = ref.read(todoRepositoryProvider);
      final updatedTodo = await repository.updateTodo(
        id,
        title: title,
        description: description,
        isCompleted: isCompleted,
        dueDate: dueDate,
        updateDueDate: updateDueDate,
      );
      todoList = sortTodoList(todoList.map((t) => t.id == id ? updatedTodo : t).toList());
      state = state.copyWith(status: TodoStatus.loaded, todoList: todoList, errorMessage: null);
    } on ApiException catch (e) {
      state = state.copyWith(status: TodoStatus.error, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(status: TodoStatus.error, errorMessage: 'Failed to update todo');
    } finally {
      state = state.copyWith(isFormSubmitting: false);
    }
  }

  Future<void> toggleTodoStatus(String id, bool isCompleted) async {
    await updateTodo(id, isCompleted: isCompleted);
  }

  Future<void> deleteTodo(String id) async {
    state = state.copyWith(status: TodoStatus.loading, errorMessage: null);
    try {
      final repository = ref.read(todoRepositoryProvider);
      await repository.deleteTodo(id);
      todoList = sortTodoList(todoList.where((t) => t.id != id).toList());
      state = state.copyWith(status: TodoStatus.loaded, todoList: todoList, errorMessage: null);
    } on ApiException catch (e) {
      state = state.copyWith(status: TodoStatus.error, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(status: TodoStatus.error, errorMessage: 'Failed to delete todo');
    }
  }

  void initializeForm(TodoEntity? todo) {
    state = state.copyWith(
      formTitle: todo?.title ?? '',
      formDescription: todo?.description ?? '',
      formDueDate: todo?.dueDate,
      isFormSubmitting: false,
    );
  }

  void setFormTitle(String title) {
    state = state.copyWith(formTitle: title);
  }

  void setFormDescription(String description) {
    state = state.copyWith(formDescription: description);
  }

  void setFormDueDate(DateTime dueDate) {
    state = state.copyWith(formDueDate: dueDate);
  }

  void clearFormDueDate() {
    state = state.copyWith(formDueDate: null);
  }
}

final todoNotifierProvider = NotifierProvider<TodoNotifier, TodoState>(TodoNotifier.new);
