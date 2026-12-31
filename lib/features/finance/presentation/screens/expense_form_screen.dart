import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_screen_background.dart';
import '../../../../shared/widgets/form_widgets.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../domain/entities/expense.dart';
import '../providers/finance_provider.dart';

class ExpenseFormScreen extends StatefulWidget {
  final Expense? expense;

  const ExpenseFormScreen({super.key, this.expense});

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  ExpenseCategory _selectedCategory = ExpenseCategory.bills;
  PaymentStatus _selectedStatus = PaymentStatus.paid;
  DateTime _selectedDate = DateTime.now();
  DateTime? _dueDate;
  bool _isRecurring = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.expense != null) {
      _isEditing = true;
      final exp = widget.expense!;
      _titleController.text = exp.title;
      _amountController.text = exp.amount.toStringAsFixed(2);
      _notesController.text = exp.notes ?? '';
      _selectedCategory = exp.category;
      _selectedStatus = exp.status;
      _selectedDate = exp.date;
      _dueDate = exp.dueDate;
      _isRecurring = exp.isRecurring;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPaid = _selectedStatus == PaymentStatus.paid;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppScreenBackground(
        child: SafeArea(
          child: Column(
            children: [
              FormTopHeader(
                title: _isEditing ? 'Edit Expenses' : 'Add Expenses',
              ),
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
                            hintText: 'e.g. Office Supplies',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a title';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

                        // Amount *
                        const FormFieldLabel(
                            text: 'Amount', requiredField: true),
                        TextFormField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: figmaInputDecoration(
                            context,
                            hintText: '0.00',
                            prefixIcon: Padding(
                              padding:
                                  const EdgeInsets.only(left: 16, right: 10),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'LKR',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: isDark
                                          ? AppColors.gray400
                                          : AppColors.gray500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter an amount';
                            }
                            if (double.tryParse(value.trim()) == null) {
                              return 'Please enter a valid amount';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

                        // Category
                        const FormFieldLabel(text: 'Category'),
                        DropdownButtonFormField<ExpenseCategory>(
                          initialValue: _selectedCategory,
                          decoration: figmaInputDecoration(context),
                          icon: const Icon(Icons.keyboard_arrow_down_rounded),
                          items: ExpenseCategory.values.map((category) {
                            return DropdownMenuItem(
                              value: category,
                              child: Text(category.displayName),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedCategory = value);
                            }
                          },
                        ),
                        const SizedBox(height: 18),

                        // Status (Paid | To Pay)
                        const FormFieldLabel(text: 'Status'),
                        Row(
                          children: [
                            Expanded(
                              child: _StatusChoiceChip(
                                label: 'Paid',
                                selected: isPaid,
                                showCheck: true,
                                onTap: () => setState(
                                    () => _selectedStatus = PaymentStatus.paid),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatusChoiceChip(
                                label: 'To Pay',
                                selected: !isPaid,
                                showCheck: false,
                                onTap: () => setState(() =>
                                    _selectedStatus = PaymentStatus.pending),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Date *
                        const FormFieldLabel(text: 'Date', requiredField: true),
                        InkWell(
                          onTap: _selectDate,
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
                              DateFormat('dd/MM/yyyy').format(_selectedDate),
                              style: TextStyle(
                                fontSize: 15,
                                color: isDark
                                    ? AppColors.gray50
                                    : AppColors.gray850,
                              ),
                            ),
                          ),
                        ),

                        if (!isPaid) ...[
                          const SizedBox(height: 18),
                          const FormFieldLabel(text: 'Due Date'),
                          InkWell(
                            onTap: _selectDueDate,
                            borderRadius: BorderRadius.circular(12),
                            child: InputDecorator(
                              decoration: figmaInputDecoration(
                                context,
                                suffixIcon: const Icon(
                                  Icons.event_outlined,
                                  size: 20,
                                  color: AppColors.gray600,
                                ),
                              ),
                              child: Text(
                                _dueDate != null
                                    ? DateFormat('dd/MM/yyyy')
                                        .format(_dueDate!)
                                    : 'Select due date (optional)',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: _dueDate != null
                                      ? (isDark
                                          ? AppColors.gray50
                                          : AppColors.gray850)
                                      : AppColors.gray350,
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),

                        // Note
                        const FormFieldLabel(text: 'Note'),
                        TextFormField(
                          controller: _notesController,
                          maxLines: 4,
                          decoration: figmaInputDecoration(
                            context,
                            hintText:
                                'Add additional details or remarks here (optional)...',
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
                  onPressed: _saveExpense,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  void _saveExpense() {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<FinanceProvider>();
      final now = DateTime.now();

      final expense = Expense(
        id: _isEditing ? widget.expense!.id : const Uuid().v4(),
        title: _titleController.text.trim(),
        amount: double.parse(_amountController.text.trim()),
        category: _selectedCategory,
        status: _selectedStatus,
        date: _selectedDate,
        dueDate: _dueDate,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        isRecurring: _isRecurring,
        createdAt: _isEditing ? widget.expense!.createdAt : now,
        updatedAt: now,
      );

      if (_isEditing) {
        provider.updateExpense(expense);
      } else {
        provider.addExpense(expense);
      }

      Navigator.pop(context);
    }
  }
}

class _StatusChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool showCheck;
  final VoidCallback onTap;

  const _StatusChoiceChip({
    required this.label,
    required this.selected,
    required this.showCheck,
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
              ? (isDark ? const Color(0xFF1E2952) : AppColors.blue75)
              : (isDark ? AppColors.gray875 : AppColors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.blue500
                : (isDark ? AppColors.gray700 : AppColors.gray175),
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (selected && showCheck) ...[
              const Icon(Icons.check_rounded,
                  size: 18, color: AppColors.blue500),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: selected
                    ? AppColors.blue500
                    : (isDark ? AppColors.gray200 : AppColors.gray700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
