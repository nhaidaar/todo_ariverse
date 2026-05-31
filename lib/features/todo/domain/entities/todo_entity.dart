import 'package:freezed_annotation/freezed_annotation.dart';

part 'todo_entity.freezed.dart';

@freezed
abstract class TodoEntity with _$TodoEntity {
  const factory TodoEntity({
    required String id,
    required String title,
    required String description,
    required bool isCompleted,
    required DateTime dueDate,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _TodoEntity;
}
