import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_screen_background.dart';
import '../../../../shared/widgets/form_widgets.dart';
import '../../domain/entities/wishlist_item.dart';
import '../providers/wishlist_provider.dart';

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

  static const List<String> _categories = [
    'Electronics',
    'Wearable',
    'Home & Living',
    'Fashion',
    'Books',
    'Travel',
    'Other',
  ];

  String? _selectedCategory;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _isEditing = true;
      _titleController.text = widget.item!.title;
      _priceController.text = widget.item!.price?.toStringAsFixed(2) ?? '';
      _linkController.text = widget.item!.link ?? '';
      _notesController.text = widget.item!.notes ?? '';
      _selectedCategory = widget.item!.category;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _linkController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
                title: _isEditing ? 'Edit Wishlist' : 'Add to Wishlist',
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
                            hintText: 'e.g. Smart Fridge',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter an item name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

                        // Price
                        const FormFieldLabel(text: 'Price'),
                        TextFormField(
                          controller: _priceController,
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
                            if (value != null &&
                                value.trim().isNotEmpty &&
                                double.tryParse(value.trim()) == null) {
                              return 'Please enter a valid number';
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
                            hintText: 'Select a category',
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

                        // Link
                        const FormFieldLabel(text: 'Link'),
                        TextFormField(
                          controller: _linkController,
                          keyboardType: TextInputType.url,
                          decoration: figmaInputDecoration(
                            context,
                            hintText: 'https://example.com/item',
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Note
                        const FormFieldLabel(text: 'Note'),
                        TextFormField(
                          controller: _notesController,
                          maxLines: 4,
                          decoration: figmaInputDecoration(
                            context,
                            hintText:
                                'Write any specific details, color, or model requirements here...',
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
      final provider = context.read<WishlistProvider>();
      final now = DateTime.now();

      final priceText = _priceController.text.trim();
      final item = WishlistItem(
        id: _isEditing ? widget.item!.id : const Uuid().v4(),
        title: _titleController.text.trim(),
        price: priceText.isEmpty ? null : double.parse(priceText),
        category: _selectedCategory,
        link: _linkController.text.trim().isEmpty
            ? null
            : _linkController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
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
