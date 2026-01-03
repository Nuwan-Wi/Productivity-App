import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/grocery_item.dart';
import '../providers/grocery_provider.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';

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
  final _categoryController = TextEditingController();
  
  GroceryStatus _selectedStatus = GroceryStatus.pending;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _isEditing = true;
      _titleController.text = widget.item!.title;
      _quantityController.text = widget.item!.quantity;
      _categoryController.text = widget.item!.category ?? '';
      _selectedStatus = widget.item!.status;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _quantityController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Grocery Item' : 'Add Grocery Item'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                controller: _titleController,
                label: 'Item Name',
                hint: 'e.g., Milk, Bread, Eggs',
                prefixIcon: Icons.shopping_basket,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter item name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _quantityController,
                label: 'Quantity',
                hint: 'e.g., 2 liters, 1 kg, 6 pieces',
                prefixIcon: Icons.numbers,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter quantity';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _categoryController,
                label: 'Category (Optional)',
                hint: 'e.g., Dairy, Vegetables, Meat',
                prefixIcon: Icons.category,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<GroceryStatus>(
                initialValue: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: GroceryStatus.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Row(
                      children: [
                        _getStatusIcon(status),
                        const SizedBox(width: 8),
                        Text(status.displayName),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedStatus = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: _isEditing ? 'Update Item' : 'Add Item',
                onPressed: _saveItem,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getStatusIcon(GroceryStatus status) {
    IconData icon;
    Color color;
    
    switch (status) {
      case GroceryStatus.pending:
        icon = Icons.pending;
        color = Colors.grey;
        break;
      case GroceryStatus.inCart:
        icon = Icons.shopping_cart;
        color = Colors.blue;
        break;
      case GroceryStatus.purchased:
        icon = Icons.check_circle;
        color = Colors.green;
        break;
    }
    
    return Icon(icon, color: color, size: 20);
  }

  void _saveItem() {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<GroceryProvider>();
      final now = DateTime.now();

      final item = GroceryItem(
        id: _isEditing ? widget.item!.id : const Uuid().v4(),
        title: _titleController.text.trim(),
        quantity: _quantityController.text.trim(),
        category: _categoryController.text.trim().isEmpty
            ? null
            : _categoryController.text.trim(),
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