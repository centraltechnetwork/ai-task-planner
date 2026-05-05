import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/task_model.dart';

/// AI Chat service with OpenAI integration and dummy fallback.
class AiService {
  final String? apiKey;
  final String baseUrl;

  AiService({this.apiKey, this.baseUrl = 'https://api.openai.com/v1'});

  bool get isConfigured => apiKey != null && apiKey!.isNotEmpty;

  Future<String> sendMessage(
    String message,
    List<Map<String, String>> history,
    List<TaskModel> currentTasks,
  ) async {
    if (isConfigured) {
      return _sendToOpenAI(message, history, currentTasks);
    }
    return _getDummyResponse(message, currentTasks);
  }

  Future<String> _sendToOpenAI(
    String message,
    List<Map<String, String>> history,
    List<TaskModel> currentTasks,
  ) async {
    try {
      final taskContext = currentTasks
          .map(
            (t) =>
                '- ${t.title} (${t.priorityLabel}, ${t.category}, ${t.isCompleted ? "done" : "pending"})',
          )
          .join('\n');

      final messages = [
        {
          'role': 'system',
          'content':
              'You are an AI productivity assistant. Help users plan their day, '
                  'manage tasks, and improve productivity. Current tasks:\n$taskContext',
        },
        ...history,
        {'role': 'user', 'content': message},
      ];

      final response = await http.post(
        Uri.parse('$baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': messages,
          'max_tokens': 500,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final choices = data['choices'] as List<dynamic>;
        final firstChoice = choices.first as Map<String, dynamic>;
        final msg = firstChoice['message'] as Map<String, dynamic>;
        return msg['content'] as String;
      } else {
        return _getDummyResponse(message, currentTasks);
      }
    } catch (_) {
      return _getDummyResponse(message, currentTasks);
    }
  }

  String _getDummyResponse(String message, List<TaskModel> tasks) {
    final lowerMessage = message.toLowerCase();
    final random = Random();

    if (lowerMessage.contains('plan') || lowerMessage.contains('schedule')) {
      return _getPlanningResponse(tasks);
    }
    if (lowerMessage.contains('reschedule') || lowerMessage.contains('move')) {
      return _getRescheduleResponse();
    }
    if (lowerMessage.contains('productivity') ||
        lowerMessage.contains('tip') ||
        lowerMessage.contains('advice')) {
      return _getProductivityTip(random);
    }
    if (lowerMessage.contains('priority') ||
        lowerMessage.contains('prioritize')) {
      return _getPriorityResponse(tasks);
    }
    if (lowerMessage.contains('hello') ||
        lowerMessage.contains('hi') ||
        lowerMessage.contains('hey')) {
      return _getGreeting(tasks);
    }

    return _getGeneralResponse(random);
  }

  String _getGreeting(List<TaskModel> tasks) {
    final pending = tasks.where((t) => !t.isCompleted).length;
    return "Hello! 👋 I'm your AI Task Planner assistant. "
        "You have $pending pending tasks. "
        "How can I help you today? I can help you:\n\n"
        "• Plan your day\n"
        "• Prioritize tasks\n"
        "• Get productivity tips\n"
        "• Reschedule tasks\n"
        "• Analyze your workload";
  }

  String _getPlanningResponse(List<TaskModel> tasks) {
    final pending = tasks.where((t) => !t.isCompleted).toList();
    if (pending.isEmpty) {
      return "You don't have any pending tasks! 🎉\n\n"
          "Here's what I suggest:\n"
          "1. Take some time to plan tomorrow's tasks\n"
          "2. Review your completed tasks for the week\n"
          "3. Set some goals for the upcoming week";
    }

    final urgent = pending.where((t) => t.priority >= 2).toList();
    final buffer = StringBuffer();
    buffer.writeln("Here's my suggested plan for today: 📋\n");

    if (urgent.isNotEmpty) {
      buffer.writeln("🔴 **High Priority (Do First):**");
      for (final task in urgent) {
        buffer.writeln("  • ${task.title} - ${task.category}");
      }
      buffer.writeln();
    }

    final normal = pending.where((t) => t.priority < 2).toList();
    if (normal.isNotEmpty) {
      buffer.writeln("🟡 **Regular Tasks:**");
      for (final task in normal) {
        buffer.writeln("  • ${task.title} - ${task.category}");
      }
    }

    buffer.writeln(
      "\n💡 **Tip:** Try to complete high-priority tasks during your "
      "peak energy hours (usually morning).",
    );

    return buffer.toString();
  }

  String _getRescheduleResponse() {
    return "I'd be happy to help you reschedule! 📅\n\n"
        "To reschedule a task:\n"
        "1. Go to your task list\n"
        "2. Tap on the task you want to reschedule\n"
        "3. Update the date and time\n\n"
        "💡 **Pro tip:** Use the Daily Planner view to drag and drop "
        "tasks to new time slots!";
  }

  String _getProductivityTip(Random random) {
    final tips = [
      "🍅 **Pomodoro Technique:** Work for 25 minutes, then take a 5-minute "
          "break. After 4 rounds, take a longer 15-30 minute break.",
      "📋 **2-Minute Rule:** If a task takes less than 2 minutes, do it now "
          "instead of adding it to your list.",
      "🎯 **Eat the Frog:** Start your day with the most difficult task. "
          "Everything else will feel easier after that!",
      "📱 **Digital Detox:** Turn off notifications during deep work sessions. "
          "Check messages only during scheduled breaks.",
      "🧘 **Mindful Planning:** Spend 10 minutes each morning planning your "
          "day. It can save hours of unfocused work.",
      "📊 **80/20 Rule:** Focus on the 20% of tasks that produce 80% of "
          "results. Identify your high-impact activities.",
      "🌙 **Evening Review:** Before bed, review what you accomplished and "
          "plan tomorrow. You'll sleep better and start faster.",
    ];
    return tips[random.nextInt(tips.length)];
  }

  String _getPriorityResponse(List<TaskModel> tasks) {
    final pending = tasks.where((t) => !t.isCompleted).toList();
    if (pending.isEmpty) {
      return "No pending tasks to prioritize! Great job staying on top of things! 🌟";
    }

    return "Here's how I'd prioritize your tasks: 🎯\n\n"
        "**Prioritization Framework:**\n"
        "1. 🔴 Urgent + Important → Do first\n"
        "2. 🟠 Important but not urgent → Schedule\n"
        "3. 🟡 Urgent but not important → Delegate\n"
        "4. 🟢 Neither → Consider removing\n\n"
        "You have ${pending.length} pending tasks. "
        "Try using the Eisenhower Matrix approach above!";
  }

  String _getGeneralResponse(Random random) {
    final responses = [
      "I can help you with task planning, scheduling, and productivity tips! "
          "What would you like help with?",
      "Need help organizing your day? I can suggest a plan based on your "
          "current tasks and priorities.",
      "I'm here to boost your productivity! Try asking me for:\n"
          "• Daily plan suggestions\n"
          "• Task prioritization\n"
          "• Productivity tips\n"
          "• Time management advice",
    ];
    return responses[random.nextInt(responses.length)];
  }
}
