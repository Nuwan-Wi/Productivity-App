import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../domain/entities/grocery_item.dart';
import '../../../../core/constants/app_colors.dart';

class GroceryCard extends StatelessWidget {
  final GroceryItem item;
  final VoidCallback onTap;
  final Function(GroceryStatus) onStatusChange;
  final VoidCallback onDelete;

  const GroceryCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onStatusChange,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Slidable(
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onTap(),
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: 'Edit',
          ),
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
          ),
        ],
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                _StatusButton(
                  status: item.status,
                  onStatusChange: onStatusChange,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                decoration: item.status == GroceryStatus.purchased
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: item.status == GroceryStatus.purchased
                                    ? Colors.grey
                                    : null,
                              ),
                            ),
                          ),
                          if (item.status == GroceryStatus.purchased)
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: onDelete,
                              tooltip: 'Delete purchased item',
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.shopping_basket,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item.quantity,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      if (item.category != null &&
                          item.category!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Chip(
                          label: Text(item.category!),
                          padding: EdgeInsets.zero,
                          labelStyle: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.grey[400]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  final GroceryStatus status;
  final Function(GroceryStatus) onStatusChange;

  const _StatusButton({
    required this.status,
    required this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<GroceryStatus>(
      initialValue: status,
      onSelected: onStatusChange,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: _getStatusColor().withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          _getStatusIcon(),
          color: _getStatusColor(),
          size: 24,
        ),
      ),
      itemBuilder: (context) => GroceryStatus.values.map((s) {
        return PopupMenuItem(
          value: s,
          child: Row(
            children: [
              Icon(
                _getIconForStatus(s),
                color: _getColorForStatus(s),
              ),
              const SizedBox(width: 8),
              Text(s.displayName),
            ],
          ),
        );
      }).toList(),
    );
  }

  IconData _getStatusIcon() {
    return _getIconForStatus(status);
  }

  Color _getStatusColor() {
    return _getColorForStatus(status);
  }

  IconData _getIconForStatus(GroceryStatus s) {
    switch (s) {
      case GroceryStatus.pending:
        return Icons.pending;
      case GroceryStatus.inCart:
        return Icons.shopping_cart;
      case GroceryStatus.purchased:
        return Icons.check_circle;
    }
  }

  Color _getColorForStatus(GroceryStatus s) {
    switch (s) {
      case GroceryStatus.pending:
        return AppColors.pending;
      case GroceryStatus.inCart:
        return AppColors.inCart;
      case GroceryStatus.purchased:
        return AppColors.purchased;
    }
  }
}