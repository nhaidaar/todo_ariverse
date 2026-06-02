import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/todo_entity.dart';
import '../providers/todo_notifier.dart';
import '../../../../shared/widgets/custom_button_widget.dart';

class AddEditTodoSheet extends ConsumerStatefulWidget {
  final TodoEntity? todo;
  const AddEditTodoSheet({super.key, this.todo});

  @override
  ConsumerState<AddEditTodoSheet> createState() => _AddEditTodoSheetState();
}

class _AddEditTodoSheetState extends ConsumerState<AddEditTodoSheet> {
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;
  final dateFormat = DateFormat('MMM dd, yyyy');

  bool get isEditing => widget.todo != null;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.todo?.title ?? '');
    descriptionController = TextEditingController(text: widget.todo?.description ?? '');
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final todoState = ref.watch(todoNotifierProvider);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(left: 24, right: 24, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Header
                    Text(
                      isEditing ? 'Edit Todo' : 'Add Todo',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.close, size: 20, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Title Field
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'To-do',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: titleController,
                      autofocus: !isEditing,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: ref.read(todoNotifierProvider.notifier).setFormTitle,
                      decoration: const InputDecoration(hintText: 'What needs to be done?'),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Description
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Description (optional)',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: ref.read(todoNotifierProvider.notifier).setFormDescription,
                      decoration: const InputDecoration(hintText: 'Add more details...'),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Due Date Field
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Due Date (optional)',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: handleDatePicker,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 20,
                              color: todoState.formDueDate != null ? AppColors.primary : AppColors.textHint,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                todoState.formDueDate != null
                                    ? dateFormat.format(todoState.formDueDate!)
                                    : 'Select a date',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: todoState.formDueDate != null ? AppColors.textPrimary : AppColors.textHint,
                                ),
                              ),
                            ),
                            if (todoState.formDueDate != null)
                              GestureDetector(
                                onTap: () => ref.read(todoNotifierProvider.notifier).clearFormDueDate(),
                                child: const Icon(Icons.close, size: 20, color: AppColors.textHint),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Submit Button
                CustomButtonWidget(
                  text: 'Done',
                  isLoading: todoState.isFormSubmitting,
                  onPressed: todoState.formTitle.trim().isEmpty ? null : handleFormSubmit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> handleDatePicker() async {
    final selectedDate = ref.read(todoNotifierProvider).formDueDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      ref.read(todoNotifierProvider.notifier).setFormDueDate(picked);
    }
  }

  Future<void> handleFormSubmit() async {
    final todoState = ref.read(todoNotifierProvider);
    final title = todoState.formTitle.trim();
    if (title.isEmpty) return;

    final notifier = ref.read(todoNotifierProvider.notifier);
    final description = todoState.formDescription.trim();
    final selectedDate = todoState.formDueDate;

    if (isEditing) {
      await notifier.updateTodo(
        widget.todo!.id,
        title: title,
        description: description.isEmpty ? " " : description,
        dueDate: selectedDate,
        updateDueDate: true,
      );
    } else {
      await notifier.createTodo(
        title: title,
        description: description.isEmpty ? " " : description,
        dueDate: selectedDate,
      );
    }

    if (mounted) Navigator.pop(context);
  }
}
