import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/widgets/task_card.dart';
import 'add_task_screen.dart';
import 'task_detail_screen.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedCategory = 'All';
  int _selectedPriority = -1; // -1 means all

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tasks = ref.watch(taskListProvider);

    final pending = tasks.where((t) => !t.isCompleted).toList();
    final completed = tasks.where((t) => t.isCompleted).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'All (${tasks.length})'),
            Tab(text: 'Pending (${pending.length})'),
            Tab(text: 'Done (${completed.length})'),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _selectedCategory = value);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'All', child: Text('All Categories')),
              const PopupMenuItem(value: 'Work', child: Text('Work')),
              const PopupMenuItem(value: 'Personal', child: Text('Personal')),
              const PopupMenuItem(value: 'Health', child: Text('Health')),
              const PopupMenuItem(value: 'Shopping', child: Text('Shopping')),
              const PopupMenuItem(value: 'Study', child: Text('Study')),
              const PopupMenuItem(value: 'Finance', child: Text('Finance')),
              const PopupMenuItem(value: 'Social', child: Text('Social')),
              const PopupMenuItem(value: 'Other', child: Text('Other')),
            ],
          ),
          PopupMenuButton<int>(
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              setState(() => _selectedPriority = value);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: -1, child: Text('All Priorities')),
              const PopupMenuItem(value: 3, child: Text('Urgent')),
              const PopupMenuItem(value: 2, child: Text('High')),
              const PopupMenuItem(value: 1, child: Text('Medium')),
              const PopupMenuItem(value: 0, child: Text('Low')),
            ],
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTaskList(tasks, theme),
          _buildTaskList(pending, theme),
          _buildTaskList(completed, theme),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTaskScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTaskList(List<dynamic> tasks, ThemeData theme) {
    var filtered = tasks.where((t) {
      if (_selectedCategory != 'All' && t.category != _selectedCategory) {
        return false;
      }
      if (_selectedPriority != -1 && t.priority != _selectedPriority) {
        return false;
      }
      return true;
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No tasks found',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final task = filtered[index];
        return TaskCard(
          task: task,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TaskDetailScreen(task: task),
            ),
          ),
          onComplete: () {
            ref.read(taskListProvider.notifier).toggleComplete(task.id);
            if (!task.isCompleted) {
              ref.read(gamificationProvider.notifier).onTaskCompleted();
            }
          },
          onDelete: () {
            ref.read(taskListProvider.notifier).deleteTask(task.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${task.title} deleted'),
                action: SnackBarAction(
                  label: 'Undo',
                  onPressed: () {
                    ref.read(taskListProvider.notifier).addTask(task);
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}
