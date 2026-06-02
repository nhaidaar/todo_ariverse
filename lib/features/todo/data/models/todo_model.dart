import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/todo_entity.dart';

part 'todo_model.freezed.dart';
part 'todo_model.g.dart';

@freezed
abstract class TodoModel with _$TodoModel {
  const factory TodoModel({
    required String id,
    required String title,
    String? description,
    required bool isCompleted,
    int? dueDate,
    required int createdAt,
    required int updatedAt,
  }) = _TodoModel;

  factory TodoModel.fromJson(Map<String, dynamic> json) => _$TodoModelFromJson(json);
}

extension TodoModelX on TodoModel {
  TodoEntity toEntity() => TodoEntity(
    id: id,
    title: title,
    description: description,
    isCompleted: isCompleted,
    dueDate: dueDate != null && dueDate! > 0 ? DateTime.fromMillisecondsSinceEpoch(dueDate! * 1000) : null,
    createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt * 1000),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAt * 1000),
  );
}

extension TodoEntityX on TodoEntity {
  TodoModel toModel() => TodoModel(
    id: id,
    title: title,
    description: description,
    isCompleted: isCompleted,
    dueDate: dueDate != null ? dueDate!.millisecondsSinceEpoch ~/ 1000 : 0,
    createdAt: createdAt.millisecondsSinceEpoch ~/ 1000,
    updatedAt: updatedAt.millisecondsSinceEpoch ~/ 1000,
  );
}
