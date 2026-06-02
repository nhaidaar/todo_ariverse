import '../../domain/entities/todo_entity.dart';

enum TodoStatus { initial, loading, loaded, error }

class TodoState {
  const TodoState({
    this.status = TodoStatus.initial,
    this.todoList = const [],
    this.errorMessage,
    this.formTitle = '',
    this.formDescription = '',
    this.formDueDate,
    this.isFormSubmitting = false,
  });

  static const Object _unset = Object();

  final TodoStatus status;
  final List<TodoEntity> todoList;
  final String? errorMessage;
  final String formTitle;
  final String formDescription;
  final DateTime? formDueDate;
  final bool isFormSubmitting;

  TodoState copyWith({
    TodoStatus? status,
    List<TodoEntity>? todoList,
    Object? errorMessage = _unset,
    String? formTitle,
    String? formDescription,
    Object? formDueDate = _unset,
    bool? isFormSubmitting,
  }) {
    return TodoState(
      status: status ?? this.status,
      todoList: todoList ?? this.todoList,
      errorMessage: identical(errorMessage, _unset) ? this.errorMessage : errorMessage as String?,
      formTitle: formTitle ?? this.formTitle,
      formDescription: formDescription ?? this.formDescription,
      formDueDate: identical(formDueDate, _unset) ? this.formDueDate : formDueDate as DateTime?,
      isFormSubmitting: isFormSubmitting ?? this.isFormSubmitting,
    );
  }
}
