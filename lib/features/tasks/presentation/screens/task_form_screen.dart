import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_screen_background.dart';
import '../../../../shared/widgets/form_widgets.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../domain/entities/task.dart';
import '../providers/task_provider.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task;

  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  TaskPriority _selectedPriority = TaskPriority.high;
  bool _isCompleted = false;
  DateTime? _selectedDueDate;
  String? _existingCategory;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      _isEditing = true;
      _titleController.text = widget.task!.title;
      _descriptionController.text = widget.task!.description ?? '';
      _selectedPriority = widget.task!.priority;
      _isCompleted = widget.task!.isCompleted;
      _selectedDueDate = widget.task!.dueDate;
      _existingCategory = widget.task!.category;
    } else {
      _selectedDueDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppScreenBackground(
        child: SafeArea(
          child: Column(
            children: [
              FormTopHeader(title: _isEditing ? 'Edit Task' : 'Add Task'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title *
                        const FormFieldLabel(text: 'Title', requiredField: true),
                        TextFormField(
                          controller: _titleController,
                          decoration: figmaInputDecoration(
                            context,
                            hintText: 'e.g. Create The login of New App',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a title';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

                        // Description
                        const FormFieldLabel(text: 'Description'),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 4,
                          decoration: figmaInputDecoration(
                            context,
                            hintText: 'Add details about this task...',
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Status (Pending | Done)
                        const FormFieldLabel(text: 'Status'),
                        Row(
                          children: [
                            Expanded(
                              child: _SelectablePill(
                                label: 'Pending',
                                selected: !_isCompleted,
                                activeBg: isDark
                                    ? const Color(0xFF3E2D14)
                                    : AppColors.orange50,
                                activeBorder: AppColors.orange600,
                                activeText: AppColors.orange600,
                                onTap: () =>
                                    setState(() => _isCompleted = false),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _SelectablePill(
                                label: 'Done',
                                selected: _isCompleted,
                                activeBg: isDark
                                    ? const Color(0xFF132E24)
                                    : AppColors.green50,
                                activeBorder: AppColors.green700,
                                activeText: AppColors.green700,
                                onTap: () =>
                                    setState(() => _isCompleted = true),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Priority (High | Medium | Low)
                        const FormFieldLabel(text: 'Priority'),
                        Row(
                          children: [
                            Expanded(
                              child: _SelectablePill(
                                label: 'High',
                                selected:
                                    _selectedPriority == TaskPriority.high,
                                activeBg: isDark
                                    ? const Color(0xFF3E1C1E)
                                    : AppColors.red100,
                                activeBorder: AppColors.red700,
                                activeText: AppColors.red700,
                                onTap: () => setState(() =>
                                    _selectedPriority = TaskPriority.high),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _SelectablePill(
                                label: 'Medium',
                                selected:
                                    _selectedPriority == TaskPriority.medium,
                                activeBg: isDark
                                    ? const Color(0xFF1E2952)
                                    : AppColors.blue75,
                                activeBorder: AppColors.blue500,
                                activeText: AppColors.blue500,
                                onTap: () => setState(() =>
                                    _selectedPriority = TaskPriority.medium),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _SelectablePill(
                                label: 'Low',
                                selected: _selectedPriority == TaskPriority.low,
                                activeBg: isDark
                                    ? const Color(0xFF132E24)
                                    : AppColors.green50,
                                activeBorder: AppColors.green700,
                                activeText: AppColors.green700,
                                onTap: () => setState(
                                    () => _selectedPriority = TaskPriority.low),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Due Date
                        const FormFieldLabel(text: 'Due Date'),
                        InkWell(
                          onTap: _selectDueDate,
                          borderRadius: BorderRadius.circular(12),
                          child: InputDecorator(
                            decoration: figmaInputDecoration(
                              context,
                              suffixIcon: const Icon(
                                Icons.calendar_today_outlined,
                                size: 20,
                                color: AppColors.gray600,
                              ),
                            ),
                            child: Text(
                              _selectedDueDate != null
                                  ? DateFormat('dd/MM/yyyy')
                                      .format(_selectedDueDate!)
                                  : 'Select due date',
                              style: TextStyle(
                                fontSize: 15,
                                color: isDark
                                    ? AppColors.gray50
                                    : AppColors.gray850,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom CTA
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: FormPrimaryButton(
                  label: _isEditing ? 'Update' : 'Add',
                  onPressed: _saveTask,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() => _selectedDueDate = picked);
    }
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<TaskProvider>();
      final now = DateTime.now();

      final task = Task(
        id: _isEditing ? widget.task!.id : const Uuid().v4(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        category: _existingCategory,
        priority: _selectedPriority,
        dueDate: _selectedDueDate,
        isCompleted: _isCompleted,
        createdAt: _isEditing ? widget.task!.createdAt : now,
        updatedAt: now,
      );

      if (_isEditing) {
        provider.updateTask(task);
      } else {
        provider.addTask(task);
      }

      Navigator.pop(context);
    }
  }
}

class _SelectablePill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color activeBg;
  final Color activeBorder;
  final Color activeText;
  final VoidCallback onTap;

  const _SelectablePill({
    required this.label,
    required this.selected,
    required this.activeBg,
    required this.activeBorder,
    required this.activeText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TapScale(
      pressedScale: 0.96,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        height: 48,
        decoration: BoxDecoration(
          color: selected
              ? activeBg
              : (isDark ? AppColors.gray875 : AppColors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? activeBorder
                : (isDark ? AppColors.gray700 : AppColors.gray175),
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (selected) ...[
              Icon(Icons.check_rounded, size: 17, color: activeText),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected
                    ? activeText
                    : (isDark ? AppColors.gray200 : AppColors.gray700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
