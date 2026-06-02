import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/todo_entity.dart';

class TodoCard extends StatelessWidget {
  final TodoEntity todo;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  const TodoCard({super.key, required this.todo, required this.onToggle, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(todo.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => showDeleteConfirmation(context),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 28),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todo.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: todo.isCompleted ? AppColors.textHint : AppColors.textPrimary,
                        decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (todo.description != null && todo.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        todo.description!,
                        style: TextStyle(
                          fontSize: 14,
                          color: todo.isCompleted ? AppColors.textHint : AppColors.textSecondary,
                          decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (todo.dueDate != null) ...[const SizedBox(height: 8), buildDueDateBadge()],
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Checkbox
              GestureDetector(
                onTap: onToggle,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: todo.isCompleted ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: todo.isCompleted ? AppColors.primary : AppColors.divider, width: 2),
                  ),
                  child: todo.isCompleted ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildDueDateBadge() {
    final isOverdue = todo.dueDate!.isBefore(DateTime.now()) && !todo.isCompleted;
    final dateFormat = DateFormat('MMM dd');

    Color badgeColor;
    Color textColor;

    if (todo.isCompleted) {
      badgeColor = AppColors.success.withValues(alpha: 0.1);
      textColor = AppColors.success;
    } else if (isOverdue) {
      badgeColor = AppColors.error.withValues(alpha: 0.1);
      textColor = AppColors.error;
    } else {
      final daysUntilDue = todo.dueDate!.difference(DateTime.now()).inDays;
      if (daysUntilDue <= 1) {
        badgeColor = const Color(0xFFFFF3E0);
        textColor = const Color(0xFFE65100);
      } else {
        badgeColor = AppColors.primary.withValues(alpha: 0.1);
        textColor = AppColors.primary;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: badgeColor, borderRadius: BorderRadius.circular(12)),
      child: Text(
        dateFormat.format(todo.dueDate!),
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: textColor),
      ),
    );
  }

  Future<bool> showDeleteConfirmation(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Todo'),
        content: Text('Are you sure to delete "${todo.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (result == true) onDelete();

    return false;
  }
}
