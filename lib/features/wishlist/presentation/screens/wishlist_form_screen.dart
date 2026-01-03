import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/wishlist_item.dart';
import '../providers/wishlist_provider.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';

class WishlistFormScreen extends StatefulWidget {
  final WishlistItem? item;

  const WishlistFormScreen({super.key, this.item});

  @override
  State<WishlistFormScreen> createState() => _WishlistFormScreenState();
}

class _WishlistFormScreenState extends State<WishlistFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _linkController = TextEditingController();
  final _notesController = TextEditingController();
  final _categoryController = TextEditingController();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _isEditing = true;
      _titleController.text = widget.item!.title;
      _priceController.text = widget.item!.price?.toString() ?? '';
      _linkController.text = widget.item!.link ?? '';
      _notesController.text = widget.item!.notes ?? '';
      _categoryController.text = widget.item!.category ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _linkController.dispose();
    _notesController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Wishlist Item' : 'Add Wishlist Item'),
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
                hint: 'e.g., Wireless Headphones',
                prefixIcon: Icons.label,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter item name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _priceController,
                label: 'Price (Optional)',
                hint: 'e.g., 99.99',
                prefixIcon: Icons.attach_money,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _linkController,
                label: 'Link (Optional)',
                hint: 'https://example.com/product',
                prefixIcon: Icons.link,
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _categoryController,
                label: 'Category (Optional)',
                hint: 'e.g., Electronics, Books',
                prefixIcon: Icons.category,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _notesController,
                label: 'Notes (Optional)',
                hint: 'Additional notes about this item',
                prefixIcon: Icons.note,
                maxLines: 4,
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

  void _saveItem() {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<WishlistProvider>();
      final now = DateTime.now();

      final item = WishlistItem(
        id: _isEditing ? widget.item!.id : const Uuid().v4(),
        title: _titleController.text.trim(),
        price: _priceController.text.isNotEmpty
            ? double.tryParse(_priceController.text.trim())
            : null,
        link: _linkController.text.trim().isEmpty
            ? null
            : _linkController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        category: _categoryController.text.trim().isEmpty
            ? null
            : _categoryController.text.trim(),
        isPurchased: _isEditing ? widget.item!.isPurchased : false,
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