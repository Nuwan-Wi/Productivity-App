import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../shared/widgets/app_animations.dart';
import '../../../../shared/widgets/app_screen_background.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../home/presentation/widgets/fixed_dashboard_header.dart';
import '../../domain/entities/task.dart';
import '../providers/task_provider.dart';

class TasksListScreen extends StatefulWidget {
  const TasksListScreen({super.key});

  @override
  State<TasksListScreen> createState() => _TasksListScreenState();
}

class _TasksListScreenState extends State<TasksListScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _filterMode = 0; // 0 = All, 1 = Pending, 2 = Done
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TaskProvider>().loadTasks();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToForm(Task? task) {
    Navigator.pushNamed(
      context,
      AppRoutes.taskForm,
      arguments: task != null ? {'task': task} : null,
    );
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<TaskProvider>().deleteTask(id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.red500),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showFocusDialog(int highPriorityCount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Focus Mode'),
        content: Text(
          highPriorityCount > 0
              ? 'Ready to focus on your $highPriorityCount high-priority ${highPriorityCount == 1 ? 'task' : 'tasks'}? Start a 25-minute deep work session.'
              : 'All high-priority tasks are clear! Start a 25-minute focus session to tackle your remaining items.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.indigoDark,
              foregroundColor: AppColors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Focus session started for 25 minutes!'),
                ),
              );
            },
            child: const Text('Start 25m'),
          ),
        ],
      ),
    );
  }

  void _showTrendsDialog(TaskProvider provider) {
    final pct = provider.totalTasks == 0
        ? 0
        : ((provider.completedTasks / provider.totalTasks) * 100).round();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Weekly Summary'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Completion Rate: $pct%'),
            const SizedBox(height: 8),
            Text('Total Tasks: ${provider.totalTasks}'),
            Text('Completed: ${provider.completedTasks}'),
            Text('Pending: ${provider.pendingTasks}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: AppFloatingAddButton(
        onPressed: () => _navigateToForm(null),
      ),
      body: AppScreenBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Fixed Header
              const FixedDashboardHeader(
                subtitle: 'Your Command Center,',
                title: 'Task Manager',
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    context.read<TaskProvider>().setSearchQuery(value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Search tasks...',
                    hintStyle: TextStyle(
                      fontSize: 15,
                      color: isDark ? AppColors.gray400 : AppColors.gray450,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: isDark ? AppColors.gray400 : AppColors.gray500,
                      size: 22,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              context.read<TaskProvider>().setSearchQuery('');
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor:
                        isDark ? AppColors.gray875 : AppColors.indigoLight,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDark ? AppColors.gray700 : AppColors.gray175,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDark ? AppColors.gray700 : AppColors.gray175,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.indigo,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),

              // Scrollable body
              Expanded(
                child: Consumer<TaskProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.indigo,
                        ),
                      );
                    }

                    final filtered = provider.tasks.where((t) {
                      if (_filterMode == 1) return !t.isCompleted;
                      if (_filterMode == 2) return t.isCompleted;
                      return true;
                    }).toList();

                    final visibleTasks =
                        _showAll ? filtered : filtered.take(6).toList();
                    final highPriorityPending = provider.tasks
                        .where((t) =>
                            !t.isCompleted && t.priority == TaskPriority.high)
                        .length;

                    return RefreshIndicator(
                      color: AppColors.indigo,
                      onRefresh: provider.loadTasks,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 130),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 3 Stat Cards
                            Row(
                              children: [
                                Expanded(
                                  child: _TaskStatCard(
                                    label: 'TOTAL',
                                    count: provider.totalTasks,
                                    icon: Icons.assignment_outlined,
                                    isSelected: _filterMode == 0,
                                    cardBg: isDark
                                        ? const Color(0xFF1A2540)
                                        : AppColors.blue100,
                                    iconBg: isDark
                                        ? const Color(0xFF263B66)
                                        : AppColors.blue300,
                                    iconColor: AppColors.blue600,
                                    countColor: isDark
                                        ? const Color(0xFF60A5FA)
                                        : AppColors.blue600,
                                    labelColor: isDark
                                        ? const Color(0xFF93C5FD)
                                        : AppColors.blue600,
                                    onTap: () =>
                                        setState(() => _filterMode = 0),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _TaskStatCard(
                                    label: 'PENDING',
                                    count: provider.pendingTasks,
                                    icon: Icons.pending_outlined,
                                    isSelected: _filterMode == 1,
                                    cardBg: isDark
                                        ? AppColors.gray875
                                        : AppColors.white,
                                    iconBg: isDark
                                        ? const Color(0xFF3E2D14)
                                        : AppColors.orange75,
                                    iconColor: AppColors.orange600,
                                    countColor: isDark
                                        ? AppColors.gray50
                                        : AppColors.gray850,
                                    labelColor: isDark
                                        ? AppColors.gray400
                                        : AppColors.gray500,
                                    onTap: () =>
                                        setState(() => _filterMode = 1),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _TaskStatCard(
                                    label: 'DONE',
                                    count: provider.completedTasks,
                                    icon: Icons.check_circle_outline_rounded,
                                    isSelected: _filterMode == 2,
                                    cardBg: isDark
                                        ? AppColors.gray875
                                        : AppColors.white,
                                    iconBg: isDark
                                        ? const Color(0xFF132E24)
                                        : AppColors.green75,
                                    iconColor: AppColors.green700,
                                    countColor: isDark
                                        ? AppColors.gray50
                                        : AppColors.gray850,
                                    labelColor: isDark
                                        ? AppColors.gray400
                                        : AppColors.gray500,
                                    onTap: () =>
                                        setState(() => _filterMode = 2),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Recent Activities Header
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.receipt_long_rounded,
                                      size: 20,
                                      color: isDark
                                          ? AppColors.gray50
                                          : AppColors.gray850,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Recent Activities',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppColors.gray50
                                            : AppColors.gray850,
                                      ),
                                    ),
                                  ],
                                ),
                                if (filtered.length > 6)
                                  GestureDetector(
                                    onTap: () =>
                                        setState(() => _showAll = !_showAll),
                                    child: Text(
                                      _showAll ? 'Show Less' : 'View All >',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.blue600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            if (visibleTasks.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 32, horizontal: 20),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.gray875
                                      : AppColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.task_alt_rounded,
                                      size: 36,
                                      color: AppColors.gray400,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'No tasks found',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? AppColors.gray300
                                            : AppColors.gray600,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              ...List.generate(visibleTasks.length, (i) {
                                final task = visibleTasks[i];
                                return StaggeredFadeSlide(
                                  index: i,
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _FigmaTaskCard(
                                      task: task,
                                      onToggle: () => provider
                                          .toggleTaskCompletion(task.id),
                                      onTap: () => _navigateToForm(task),
                                      onDelete: () => _confirmDelete(task.id),
                                    ),
                                  ),
                                );
                              }),

                            const SizedBox(height: 16),

                            // Focus Mode Promo Card
                            _PromoBannerCard(
                              backgroundColor: AppColors.blue800,
                              eyebrow: 'Focus Mode',
                              eyebrowColor: AppColors.blue200,
                              body:
                                  'You have $highPriorityPending high-priority ${highPriorityPending == 1 ? 'task' : 'tasks'} remaining today. Switch to focus mode to silence notifications.',
                              buttonLabel: 'Start Session',
                              buttonBg: AppColors.blue200,
                              buttonTextColor: AppColors.blue900,
                              watermarkIcon: Icons.timer_outlined,
                              onPressed: () =>
                                  _showFocusDialog(highPriorityPending),
                            ),
                            const SizedBox(height: 16),

                            // Weekly Summary Promo Card
                            _PromoBannerCard(
                              backgroundColor: const Color(0xFF993D00),
                              eyebrow: 'Weekly Summary',
                              eyebrowColor: const Color(0xFFFFDBCC),
                              body:
                                  "You've completed ${provider.completedTasks} tasks so far. Keep up the great work!",
                              buttonLabel: 'View Trends',
                              buttonBg: const Color(0xFFFFC4AA),
                              buttonTextColor: const Color(0xFF732C00),
                              watermarkIcon: Icons.trending_up_rounded,
                              onPressed: () => _showTrendsDialog(provider),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskStatCard extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;
  final bool isSelected;
  final Color cardBg;
  final Color iconBg;
  final Color iconColor;
  final Color countColor;
  final Color labelColor;
  final VoidCallback onTap;

  const _TaskStatCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.isSelected,
    required this.cardBg,
    required this.iconBg,
    required this.iconColor,
    required this.countColor,
    required this.labelColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TapScale(
      pressedScale: 0.95,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(color: AppColors.indigo, width: 1.5)
              : Border.all(color: Colors.transparent, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(height: 10),
            AnimatedIntCount(
              value: count,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: countColor,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: labelColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FigmaTaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _FigmaTaskCard({
    required this.task,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final done = task.isCompleted;

    return Slidable(
      endActionPane: ActionPane(
        motion: const StretchMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onTap(),
            backgroundColor: AppColors.indigo,
            foregroundColor: AppColors.white,
            icon: Icons.edit_outlined,
            label: 'Edit',
            borderRadius: BorderRadius.circular(12),
          ),
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: AppColors.red500,
            foregroundColor: AppColors.white,
            icon: Icons.delete_outline_rounded,
            label: 'Delete',
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
      child: Material(
        color: done
            ? (isDark ? AppColors.gray900 : AppColors.indigoLight)
            : (isDark ? AppColors.gray875 : AppColors.white),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.gray700 : AppColors.gray100,
              ),
              boxShadow: done
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black
                            .withValues(alpha: isDark ? 0.2 : 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: AnimatedCheckBox(
                    checked: done,
                    activeColor: AppColors.blue500,
                    inactiveBorderColor: AppColors.blue700,
                    onTap: onToggle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          decoration: done ? TextDecoration.lineThrough : null,
                          color: done
                              ? AppColors.gray450
                              : (isDark
                                  ? AppColors.gray50
                                  : AppColors.gray850),
                        ),
                      ),
                      if (task.description != null &&
                          task.description!.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          task.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: done
                                ? AppColors.gray400
                                : (isDark
                                    ? AppColors.gray350
                                    : AppColors.gray600),
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          if (!done) _priorityChip(task.priority),
                          if (task.category != null &&
                              task.category!.trim().isNotEmpty)
                            _metaChip(
                              icon: Icons.work_outline_rounded,
                              label: task.category!,
                              bg: done
                                  ? AppColors.gray100
                                  : AppColors.blue200.withValues(alpha: 0.7),
                              fg: done ? AppColors.gray500 : AppColors.blue900,
                            ),
                          if (task.dueDate != null)
                            _metaChip(
                              icon: Icons.calendar_today_outlined,
                              label: DateFormat('d/M/yyyy')
                                  .format(task.dueDate!),
                              bg: isDark
                                  ? AppColors.gray700
                                  : AppColors.gray75,
                              fg: isDark
                                  ? AppColors.gray300
                                  : AppColors.gray600,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _priorityChip(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return _metaChip(
          icon: Icons.flag_outlined,
          label: 'High',
          bg: AppColors.red100,
          fg: AppColors.red700,
        );
      case TaskPriority.medium:
        return _metaChip(
          icon: Icons.flag_outlined,
          label: 'Medium',
          bg: const Color(0xFF993D00),
          fg: AppColors.white,
        );
      case TaskPriority.low:
        return _metaChip(
          icon: Icons.flag_outlined,
          label: 'Low',
          bg: AppColors.green75,
          fg: AppColors.green600,
        );
    }
  }

  Widget _metaChip({
    required IconData icon,
    required String label,
    required Color bg,
    required Color fg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoBannerCard extends StatelessWidget {
  final Color backgroundColor;
  final String eyebrow;
  final Color eyebrowColor;
  final String body;
  final String buttonLabel;
  final Color buttonBg;
  final Color buttonTextColor;
  final IconData watermarkIcon;
  final VoidCallback onPressed;

  const _PromoBannerCard({
    required this.backgroundColor,
    required this.eyebrow,
    required this.eyebrowColor,
    required this.body,
    required this.buttonLabel,
    required this.buttonBg,
    required this.buttonTextColor,
    required this.watermarkIcon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -14,
            bottom: -18,
            child: Icon(
              watermarkIcon,
              size: 110,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: eyebrowColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonBg,
                    foregroundColor: buttonTextColor,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(
                    buttonLabel,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: buttonTextColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
