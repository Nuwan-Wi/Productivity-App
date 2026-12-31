import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../../shared/widgets/app_screen_background.dart';
import '../../../../shared/widgets/form_widgets.dart';
import '../../domain/entities/grocery_item.dart';
import '../providers/grocery_provider.dart';

class GroceryFormScreen extends StatefulWidget {
  final GroceryItem? item;

  const GroceryFormScreen({super.key, this.item});

  @override
  State<GroceryFormScreen> createState() => _GroceryFormScreenState();
}

class _GroceryFormScreenState extends State<GroceryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _quantityController = TextEditingController();

  static const List<String> _categories = [
    'Produce',
    'Dairy',
    'Bakery',
    'Meat & Seafood',
    'Beverages',
    'Snacks',
    'Household',
    'Other',
  ];

  String? _selectedCategory;
  GroceryStatus _selectedStatus = GroceryStatus.pending;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _isEditing = true;
      _titleController.text = widget.item!.title;
      _quantityController.text = widget.item!.quantity;
      _selectedCategory = widget.item!.category;
      _selectedStatus = widget.item!.status;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoryItems = [
      ..._categories,
      if (_selectedCategory != null && !_categories.contains(_selectedCategory))
        _selectedCategory!,
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppScreenBackground(
        child: SafeArea(
          child: Column(
            children: [
              FormTopHeader(
                title: _isEditing ? 'Edit Grocery' : 'Add To Cart',
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Item Name *
                        const FormFieldLabel(
                          text: 'Item Name',
                          requiredField: true,
                        ),
                        TextFormField(
                          controller: _titleController,
                          decoration: figmaInputDecoration(
                            context,
                            hintText: 'e.g. Milk',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter an item name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

                        // Quantity *
                        const FormFieldLabel(
                          text: 'Quantity',
                          requiredField: true,
                        ),
                        TextFormField(
                          controller: _quantityController,
                          decoration: figmaInputDecoration(
                            context,
                            hintText: 'e.g. 2 Bottles',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a quantity';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

                        // Category
                        const FormFieldLabel(text: 'Category'),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedCategory,
                          decoration: figmaInputDecoration(
                            context,
                            hintText: 'Select Category',
                          ),
                          icon: const Icon(Icons.keyboard_arrow_down_rounded),
                          items: categoryItems.map((cat) {
                            return DropdownMenuItem(
                              value: cat,
                              child: Text(cat),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => _selectedCategory = value);
                          },
                        ),
                        const SizedBox(height: 18),

                        // Status
                        const FormFieldLabel(text: 'Status'),
                        DropdownButtonFormField<GroceryStatus>(
                          initialValue: _selectedStatus,
                          decoration: figmaInputDecoration(context),
                          icon: const Icon(Icons.keyboard_arrow_down_rounded),
                          items: GroceryStatus.values.map((status) {
                            return DropdownMenuItem(
                              value: status,
                              child: Text(status.displayName),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedStatus = value);
                            }
                          },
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
                  onPressed: _saveItem,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveItem() {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<GroceryProvider>();
      final now = DateTime.now();

      final item = GroceryItem(
        id: _isEditing ? widget.item!.id : const Uuid().v4(),
        title: _titleController.text.trim(),
        quantity: _quantityController.text.trim(),
        category: _selectedCategory,
        status: _selectedStatus,
        createdAt: _isEditing ? widget.item!.createdAt : now,
        updatedAt: now,
      );

      if (_isEditing) {
        provider.updateItem(item);
      } else {
        provider.addItem(item);
      }

      Navigator.pop(context);
    }
  }
}
