import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/app_providers.dart';
import '../../../models/task_model.dart';

class AddTaskScreen extends ConsumerStatefulWidget {
  final TaskModel? existingTask;

  const AddTaskScreen({super.key, this.existingTask});

  @override
  ConsumerState<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends ConsumerState<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  int _priority = AppConstants.priorityMedium;
  String _category = 'Other';
  bool _hasAlarm = true;
  bool _repeatAlarm = false;
  bool _persistentAlarm = false;

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final task = widget.existingTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController =
        TextEditingController(text: task?.description ?? '');
    _selectedDate = task?.dateTime ?? DateTime.now();
    _selectedTime = task != null
        ? TimeOfDay.fromDateTime(task.dateTime)
        : TimeOfDay.now();
    _priority = task?.priority ?? AppConstants.priorityMedium;
    _category = task?.category ?? 'Other';
    _hasAlarm = task?.hasAlarm ?? true;
    _repeatAlarm = task?.repeatAlarm ?? false;
    _persistentAlarm = task?.persistentAlarm ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (time != null) setState(() => _selectedTime = time);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final dateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final now = DateTime.now();
    final task = TaskModel(
      id: widget.existingTask?.id ?? '',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      dateTime: dateTime,
      priority: _priority,
      category: _category,
      isCompleted: widget.existingTask?.isCompleted ?? false,
      hasAlarm: _hasAlarm,
      repeatAlarm: _repeatAlarm,
      persistentAlarm: _persistentAlarm,
      createdAt: widget.existingTask?.createdAt ?? now,
      updatedAt: now,
    );

    if (_isEditing) {
      ref.read(taskListProvider.notifier).updateTask(task);
    } else {
      ref.read(taskListProvider.notifier).addTask(task);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Task' : 'Add Task'),
        actions: [
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Title
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                prefixIcon: Icon(Icons.title),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Please enter a title';
                }
                return null;
              },
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 24),

            // Date & Time
            Text('Schedule', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(
                      '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.access_time, size: 18),
                    label: Text(_selectedTime.format(context)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Priority
            Text('Priority', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Low')),
                ButtonSegment(value: 1, label: Text('Medium')),
                ButtonSegment(value: 2, label: Text('High')),
                ButtonSegment(value: 3, label: Text('Urgent')),
              ],
              selected: {_priority},
              onSelectionChanged: (s) => setState(() => _priority = s.first),
            ),
            const SizedBox(height: 24),

            // Category
            Text('Category', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.defaultCategories.map((cat) {
                final selected = _category == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  onSelected: (_) => setState(() => _category = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Alarm settings
            Text('Alarm & Notifications', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Enable Alarm'),
              subtitle: const Text('Get notified when task is due'),
              value: _hasAlarm,
              onChanged: (v) => setState(() => _hasAlarm = v),
            ),
            if (_hasAlarm) ...[
              SwitchListTile(
                title: const Text('Repeat Alarm'),
                subtitle: const Text('Alarm repeats daily at the same time'),
                value: _repeatAlarm,
                onChanged: (v) => setState(() => _repeatAlarm = v),
              ),
              SwitchListTile(
                title: const Text('Persistent Alarm'),
                subtitle: const Text('Alarm persists until task is completed'),
                value: _persistentAlarm,
                onChanged: (v) => setState(() => _persistentAlarm = v),
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
