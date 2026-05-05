import 'package:hive_flutter/hive_flutter.dart';
import '../core/constants/app_constants.dart';
import '../models/task_model.dart';
import '../models/gamification_model.dart';

class LocalStorageService {
  static late Box<TaskModel> _taskBox;
  static late Box<GamificationModel> _gamificationBox;
  static late Box<dynamic> _settingsBox;

  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(TaskModelAdapter());
    Hive.registerAdapter(GamificationModelAdapter());

    _taskBox = await Hive.openBox<TaskModel>(AppConstants.taskBoxName);
    _gamificationBox = await Hive.openBox<GamificationModel>(
      AppConstants.gamificationBoxName,
    );
    _settingsBox = await Hive.openBox(AppConstants.settingsBoxName);
  }

  // Task operations
  static List<TaskModel> getAllTasks() => _taskBox.values.toList();

  static Future<void> saveTask(TaskModel task) async {
    await _taskBox.put(task.id, task);
  }

  static Future<void> deleteTask(String id) async {
    await _taskBox.delete(id);
  }

  static TaskModel? getTask(String id) => _taskBox.get(id);

  static List<TaskModel> getTasksByDate(DateTime date) {
    return _taskBox.values.where((task) {
      return task.dateTime.year == date.year &&
          task.dateTime.month == date.month &&
          task.dateTime.day == date.day;
    }).toList();
  }

  static List<TaskModel> getIncompleteTasks() {
    return _taskBox.values.where((task) => !task.isCompleted).toList();
  }

  // Gamification operations
  static GamificationModel getGamification() {
    return _gamificationBox.get('current') ?? const GamificationModel();
  }

  static Future<void> saveGamification(GamificationModel model) async {
    await _gamificationBox.put('current', model);
  }

  // Settings operations
  static T? getSetting<T>(String key) => _settingsBox.get(key) as T?;

  static Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  static bool get isDarkMode => _settingsBox.get('darkMode', defaultValue: false) as bool;

  static Future<void> setDarkMode(bool value) async {
    await _settingsBox.put('darkMode', value);
  }

  static bool get hasCompletedOnboarding =>
      _settingsBox.get('onboardingComplete', defaultValue: false) as bool;

  static Future<void> setOnboardingComplete() async {
    await _settingsBox.put('onboardingComplete', true);
  }
}
