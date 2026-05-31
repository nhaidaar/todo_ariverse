import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/remote/todo_remote_datasource.dart';
import '../../data/datasources/remote/todo_remote_datasource_impl.dart';
import '../../data/repositories/todo_repository_impl.dart';
import '../../domain/repositories/todo_repository.dart';

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

final todoRemoteDataSourceProvider = Provider<TodoRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return TodoRemoteDataSourceImpl(dio: dioClient.dio);
});

final todoRepositoryProvider = Provider<TodoRepository>((ref) {
  final remoteDataSource = ref.watch(todoRemoteDataSourceProvider);
  return TodoRepositoryImpl(remoteDataSource: remoteDataSource);
});
