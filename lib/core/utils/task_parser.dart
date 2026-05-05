import '../../models/task_model.dart';
import '../constants/app_constants.dart';

/// Parses natural language input into structured task data.
class TaskParser {
  TaskParser._();

  static TaskModel parseVoiceInput(String input) {
    final now = DateTime.now();
    final words = input.toLowerCase().trim();

    final title = _extractTitle(input);
    final date = _extractDate(words, now);
    final time = _extractTime(words, now);
    final priority = _extractPriority(words);
    final category = _extractCategory(words);

    final scheduledDate = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    return TaskModel(
      id: '',
      title: title,
      description: '',
      dateTime: scheduledDate,
      priority: priority,
      category: category,
      isCompleted: false,
      hasAlarm: true,
      createdAt: now,
      updatedAt: now,
    );
  }

  static String _extractTitle(String input) {
    var title = input;
    // Remove time-related phrases
    final patterns = [
      RegExp(r'\b(today|tomorrow|next week|next month)\b', caseSensitive: false),
      RegExp(r'\bat\s+\d{1,2}(:\d{2})?\s*(am|pm)?\b', caseSensitive: false),
      RegExp(r'\b(high|medium|low|urgent)\s+priority\b', caseSensitive: false),
      RegExp(r'\bpriority\s+(high|medium|low|urgent)\b', caseSensitive: false),
      RegExp(r'\b(morning|afternoon|evening|night)\b', caseSensitive: false),
    ];

    for (final pattern in patterns) {
      title = title.replaceAll(pattern, '');
    }

    title = title.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (title.isEmpty) title = input.trim();

    // Capitalize first letter
    return title[0].toUpperCase() + title.substring(1);
  }

  static DateTime _extractDate(String input, DateTime now) {
    if (input.contains('tomorrow')) {
      return now.add(const Duration(days: 1));
    }
    if (input.contains('next week')) {
      return now.add(const Duration(days: 7));
    }
    if (input.contains('next month')) {
      return DateTime(now.year, now.month + 1, now.day);
    }
    return now;
  }

  static DateTime _extractTime(String input, DateTime now) {
    // Match patterns like "at 3pm", "at 3:30pm", "at 15:00"
    final timePattern = RegExp(r'at\s+(\d{1,2})(?::(\d{2}))?\s*(am|pm)?');
    final match = timePattern.firstMatch(input);

    if (match != null) {
      var hour = int.parse(match.group(1)!);
      final minute = match.group(2) != null ? int.parse(match.group(2)!) : 0;
      final period = match.group(3);

      if (period == 'pm' && hour != 12) hour += 12;
      if (period == 'am' && hour == 12) hour = 0;

      return DateTime(now.year, now.month, now.day, hour, minute);
    }

    // Match time of day keywords
    if (input.contains('morning')) {
      return DateTime(now.year, now.month, now.day, 9, 0);
    }
    if (input.contains('afternoon')) {
      return DateTime(now.year, now.month, now.day, 14, 0);
    }
    if (input.contains('evening')) {
      return DateTime(now.year, now.month, now.day, 18, 0);
    }
    if (input.contains('night')) {
      return DateTime(now.year, now.month, now.day, 21, 0);
    }

    // Default: 1 hour from now
    return now.add(const Duration(hours: 1));
  }

  static int _extractPriority(String input) {
    if (input.contains('urgent')) return AppConstants.priorityUrgent;
    if (input.contains('high')) return AppConstants.priorityHigh;
    if (input.contains('low')) return AppConstants.priorityLow;
    return AppConstants.priorityMedium;
  }

  static String _extractCategory(String input) {
    final categories = {
      'work': 'Work',
      'meeting': 'Work',
      'office': 'Work',
      'personal': 'Personal',
      'home': 'Personal',
      'health': 'Health',
      'gym': 'Health',
      'exercise': 'Health',
      'doctor': 'Health',
      'shop': 'Shopping',
      'buy': 'Shopping',
      'grocery': 'Shopping',
      'study': 'Study',
      'learn': 'Study',
      'read': 'Study',
      'money': 'Finance',
      'pay': 'Finance',
      'bill': 'Finance',
      'friend': 'Social',
      'party': 'Social',
      'dinner': 'Social',
    };

    for (final entry in categories.entries) {
      if (input.contains(entry.key)) {
        return entry.value;
      }
    }

    return 'Other';
  }
}
