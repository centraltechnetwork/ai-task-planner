class AppConstants {
  AppConstants._();

  static const String appName = 'AI Task Planner';
  static const String appVersion = '1.0.0';

  // Hive box names
  static const String taskBoxName = 'tasks';
  static const String userBoxName = 'user_data';
  static const String settingsBoxName = 'settings';
  static const String gamificationBoxName = 'gamification';

  // Firebase collections
  static const String tasksCollection = 'tasks';
  static const String usersCollection = 'users';
  static const String gamificationCollection = 'gamification';

  // AI Chat
  static const String openAiBaseUrl = 'https://api.openai.com/v1';
  static const int maxChatHistory = 50;

  // Gamification
  static const int pointsPerTask = 10;
  static const int pointsPerStreak = 25;
  static const int streakBonusThreshold = 7;
  static const int maxDailyPoints = 200;

  // Notification channels
  static const String taskReminderChannelId = 'task_reminders';
  static const String taskReminderChannelName = 'Task Reminders';
  static const String persistentAlarmChannelId = 'persistent_alarms';
  static const String persistentAlarmChannelName = 'Persistent Alarms';

  // Priority levels
  static const int priorityLow = 0;
  static const int priorityMedium = 1;
  static const int priorityHigh = 2;
  static const int priorityUrgent = 3;

  // Categories
  static const List<String> defaultCategories = [
    'Work',
    'Personal',
    'Health',
    'Shopping',
    'Study',
    'Finance',
    'Social',
    'Other',
  ];
}
