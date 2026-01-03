import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../../domain/entities/task.dart';

class TaskFilter extends StatelessWidget {
  const TaskFilter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filters',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              TextButton(
                onPressed: () {
                  context.read<TaskProvider>().clearFilters();
                  Navigator.pop(context);
                },
                child: const Text('Clear All'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Consumer<TaskProvider>(
            builder: (context, provider, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Category Filter
                  Text(
                    'Category',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: provider.selectedCategory == null,
                        onSelected: (_) => provider.setCategory(null),
                      ),
                      ...provider.getCategories().map((category) {
                        return FilterChip(
                          label: Text(category),
                          selected: provider.selectedCategory == category,
                          onSelected: (_) => provider.setCategory(category),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Priority Filter
                  Text(
                    'Priority',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: provider.selectedPriority == null,
                        onSelected: (_) => provider.setPriority(null),
                      ),
                      ...TaskPriority.values.map((priority) {
                        return FilterChip(
                          label: Text(priority.displayName),
                          selected: provider.selectedPriority == priority,
                          onSelected: (_) => provider.setPriority(priority),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Completion Filter
                  SwitchListTile(
                    title: const Text('Show Completed Only'),
                    value: provider.showCompletedOnly,
                    onChanged: (_) => provider.toggleShowCompleted(),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Apply Filters'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}