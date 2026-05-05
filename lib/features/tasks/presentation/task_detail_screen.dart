import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/date_utils.dart';
import '../../../models/task_model.dart';
import '../../../services/notification_service.dart';
import 'add_task_screen.dart';

class TaskDetailScreen extends ConsumerWidget {
  final TaskModel task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // Watch task list to get the latest version
    final tasks = ref.watch(taskListProvider);
    final currentTask = tasks.where((t) => t.id == task.id).firstOrNull ?? task;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddTaskScreen(existingTask: currentTask),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete Task'),
                  content: const Text(
                    'Are you sure you want to delete this task?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () {
                        ref
                            .read(taskListProvider.notifier)
                            .deleteTask(currentTask.id);
                        Navigator.pop(ctx);
                        Navigator.pop(context);
                      },
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Status & Priority card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          currentTask.title,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            decoration: currentTask.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: currentTask.isCompleted
                              ? Colors.green.withValues(alpha: 0.1)
                              : AppColors.getPriorityColor(currentTask.priority)
                                  .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          currentTask.isCompleted
                              ? 'Completed'
                              : currentTask.priorityLabel,
                          style: TextStyle(
                            color: currentTask.isCompleted
                                ? Colors.green
                                : AppColors.getPriorityColor(
                                    currentTask.priority,
                                  ),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (currentTask.description.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      currentTask.description,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Details card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.calendar_today,
                    label: 'Date',
                    value: AppDateUtils.formatDate(currentTask.dateTime),
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.access_time,
                    label: 'Time',
                    value: AppDateUtils.formatTime(currentTask.dateTime),
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.label_outline,
                    label: 'Category',
                    value: currentTask.category,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.alarm,
                    label: 'Alarm',
                    value: currentTask.hasAlarm ? 'Enabled' : 'Disabled',
                  ),
                  if (currentTask.hasAlarm) ...[
                    const Divider(height: 24),
                    _DetailRow(
                      icon: Icons.repeat,
                      label: 'Repeat',
                      value: currentTask.repeatAlarm ? 'Yes' : 'No',
                    ),
                    const Divider(height: 24),
                    _DetailRow(
                      icon: Icons.notifications_active,
                      label: 'Persistent',
                      value: currentTask.persistentAlarm ? 'Yes' : 'No',
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    ref
                        .read(taskListProvider.notifier)
                        .toggleComplete(currentTask.id);
                    if (!currentTask.isCompleted) {
                      ref
                          .read(gamificationProvider.notifier)
                          .onTaskCompleted();
                    }
                  },
                  icon: Icon(
                    currentTask.isCompleted
                        ? Icons.undo
                        : Icons.check_circle,
                  ),
                  label: Text(
                    currentTask.isCompleted
                        ? 'Mark Incomplete'
                        : 'Mark Complete',
                  ),
                ),
              ),
              if (!currentTask.isCompleted && currentTask.hasAlarm) ...[
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => _showSnoozeDialog(context, ref, currentTask),
                  icon: const Icon(Icons.snooze),
                  label: const Text('Snooze'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _showSnoozeDialog(
    BuildContext context,
    WidgetRef ref,
    TaskModel task,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Snooze for...'),
        children: [
          for (final minutes in [5, 10, 15, 30, 60])
            SimpleDialogOption(
              onPressed: () {
                NotificationService.snoozeTask(task, minutes);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Snoozed for $minutes minutes'),
                  ),
                );
              },
              child: Text(
                minutes < 60 ? '$minutes minutes' : '1 hour',
                style: const TextStyle(fontSize: 16),
              ),
            ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Text(label, style: theme.textTheme.bodyMedium),
        const Spacer(),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
