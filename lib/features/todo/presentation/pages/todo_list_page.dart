import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/todo_entity.dart';
import '../providers/todo_notifier.dart';
import '../providers/todo_state.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../widgets/todo_shimmer.dart';
import '../widgets/todo_card.dart';
import 'add_edit_todo_sheet.dart';

class TodoListPage extends ConsumerStatefulWidget {
  const TodoListPage({super.key});

  @override
  ConsumerState<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends ConsumerState<TodoListPage> {
  final RefreshController refreshController = RefreshController();

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(todoNotifierProvider.notifier).getTodoList(),
    );
  }

  @override
  void dispose() {
    refreshController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final todoState = ref.watch(todoNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                'Todos',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),

            Expanded(
              child: switch (todoState.status) {
                TodoStatus.initial => const TodoShimmer(),
                TodoStatus.loading => const TodoShimmer(),

                TodoStatus.error => ErrorStateWidget(
                  title: 'Something went wrong',
                  message:
                      todoState.errorMessage ?? 'An unexpected error occurred',
                  onRetry: () =>
                      ref.read(todoNotifierProvider.notifier).getTodoList(),
                ),

                TodoStatus.loaded => SmartRefresher(
                  controller: refreshController,
                  onRefresh: onRefresh,
                  header: const ClassicHeader(
                    completeText: 'Refresh completed',
                    refreshingText: 'Refreshing...',
                    idleText: 'Pull down to refresh',
                    releaseText: 'Release to refresh',
                  ),
                  child: todoState.todoList.isEmpty
                      ? const EmptyStateWidget(
                          title: 'Todos you add will appear here',
                          subtitle: 'Tap + to create your first todo',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          itemCount: todoState.todoList.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final todo = todoState.todoList[index];
                            return TodoCard(
                              todo: todo,
                              onToggle: () => toggleTodo(todo),
                              onTap: () => handleEditTodoSheet(todo),
                              onDelete: () => deleteTodo(todo),
                            );
                          },
                        ),
                ),
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: handleAddTodoSheet,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(16),
        ),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Future<void> onRefresh() async {
    await ref.read(todoNotifierProvider.notifier).getTodoList();
    refreshController.refreshCompleted();
  }

  Future<void> toggleTodo(TodoEntity todo) async {
    await ref
        .read(todoNotifierProvider.notifier)
        .toggleTodoStatus(todo.id, !todo.isCompleted);
  }

  Future<void> deleteTodo(TodoEntity todo) async {
    await ref.read(todoNotifierProvider.notifier).deleteTodo(todo.id);
  }

  void handleAddTodoSheet() {
    ref.read(todoNotifierProvider.notifier).initializeForm(null);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddEditTodoSheet(),
    );
  }

  void handleEditTodoSheet(TodoEntity todo) {
    ref.read(todoNotifierProvider.notifier).initializeForm(todo);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEditTodoSheet(todo: todo),
    );
  }
}
