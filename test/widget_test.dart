import 'package:flutter_test/flutter_test.dart';
import 'package:ai_task_planner/core/utils/task_parser.dart';
import 'package:ai_task_planner/core/constants/app_constants.dart';
import 'package:ai_task_planner/models/chat_message_model.dart';
import 'package:ai_task_planner/models/gamification_model.dart';
import 'package:ai_task_planner/models/user_model.dart';

void main() {
  group('TaskParser', () {
    test('parses voice input with time', () {
      final task = TaskParser.parseVoiceInput('Meeting with team at 3pm');
      expect(task.title, isNotEmpty);
      expect(task.dateTime.hour, 15);
    });

    test('parses priority from input', () {
      final task =
          TaskParser.parseVoiceInput('Submit report high priority');
      expect(task.priority, AppConstants.priorityHigh);
    });

    test('parses tomorrow date', () {
      final task = TaskParser.parseVoiceInput('Buy groceries tomorrow');
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      expect(task.dateTime.day, tomorrow.day);
    });

    test('parses category from keywords', () {
      final task = TaskParser.parseVoiceInput('Go to gym at 7am');
      expect(task.category, 'Health');
    });

    test('defaults to medium priority', () {
      final task = TaskParser.parseVoiceInput('Some random task');
      expect(task.priority, AppConstants.priorityMedium);
    });
  });

  group('ChatMessageModel', () {
    test('creates from map correctly', () {
      final map = {
        'id': 'test-id',
        'content': 'Hello',
        'role': 'user',
        'timestamp': '2024-01-01T00:00:00.000',
      };
      final message = ChatMessageModel.fromMap(map);
      expect(message.id, 'test-id');
      expect(message.content, 'Hello');
      expect(message.role, MessageRole.user);
    });

    test('converts to map correctly', () {
      final message = ChatMessageModel(
        id: 'test-id',
        content: 'Hello',
        role: MessageRole.assistant,
        timestamp: DateTime(2024, 1, 1),
      );
      final map = message.toMap();
      expect(map['id'], 'test-id');
      expect(map['role'], 'assistant');
    });
  });

  group('GamificationModel', () {
    test('level returns correct value based on points', () {
      expect(const GamificationModel(totalPoints: 0).level, 'Beginner');
      expect(const GamificationModel(totalPoints: 100).level, 'Intermediate');
      expect(const GamificationModel(totalPoints: 500).level, 'Advanced');
      expect(const GamificationModel(totalPoints: 1000).level, 'Expert');
      expect(const GamificationModel(totalPoints: 5000).level, 'Master');
    });

    test('copyWith works correctly', () {
      const model = GamificationModel(totalPoints: 100, currentStreak: 5);
      final updated = model.copyWith(totalPoints: 200);
      expect(updated.totalPoints, 200);
      expect(updated.currentStreak, 5);
    });
  });

  group('UserModel', () {
    test('creates from map correctly', () {
      final map = {
        'uid': 'user-123',
        'email': 'test@example.com',
        'displayName': 'Test User',
        'createdAt': '2024-01-01T00:00:00.000',
        'lastLogin': '2024-01-01T00:00:00.000',
      };
      final user = UserModel.fromMap(map);
      expect(user.uid, 'user-123');
      expect(user.email, 'test@example.com');
    });
  });
}
