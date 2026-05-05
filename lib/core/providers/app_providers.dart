import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/task_model.dart';
import '../../models/chat_message_model.dart';
import '../../models/gamification_model.dart';
import '../../services/local_storage_service.dart';
import '../../services/auth_service.dart';
import '../../services/ai_service.dart';
import '../../services/firebase_service.dart';
import '../../services/notification_service.dart';
import '../constants/app_constants.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// --- Theme Provider ---
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) => ThemeModeNotifier(),
);

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier()
      : super(
          LocalStorageService.isDarkMode ? ThemeMode.dark : ThemeMode.light,
        );

  void toggle() {
    final isDark = state == ThemeMode.dark;
    state = isDark ? ThemeMode.light : ThemeMode.dark;
    LocalStorageService.setDarkMode(!isDark);
  }

  void setMode(ThemeMode mode) {
    state = mode;
    LocalStorageService.setDarkMode(mode == ThemeMode.dark);
  }
}

// --- Auth Provider ---
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref.read(authServiceProvider)),
);

class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final String? error;
  final String? userEmail;
  final String? displayName;

  const AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.error,
    this.userEmail,
    this.displayName,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    String? error,
    String? userEmail,
    String? displayName,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      userEmail: userEmail ?? this.userEmail,
      displayName: displayName ?? this.displayName,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AuthState());

  Future<bool> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _authService.signInWithEmail(email, password);
      if (user != null) {
        state = state.copyWith(
          isAuthenticated: true,
          isLoading: false,
          userEmail: user.email,
          displayName: user.displayName,
        );
        return true;
      }
      state = state.copyWith(
        isLoading: false,
        error: 'Sign in failed',
      );
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> signUp(String email, String password, String name) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _authService.signUpWithEmail(email, password, name);
      if (user != null) {
        state = state.copyWith(
          isAuthenticated: true,
          isLoading: false,
          userEmail: user.email,
          displayName: user.displayName,
        );
        return true;
      }
      state = state.copyWith(isLoading: false, error: 'Sign up failed');
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _authService.signInWithGoogle();
      if (user != null) {
        state = state.copyWith(
          isAuthenticated: true,
          isLoading: false,
          userEmail: user.email,
          displayName: user.displayName,
        );
        return true;
      }
      state = state.copyWith(isLoading: false, error: 'Google sign in failed');
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    state = const AuthState();
  }
}

// --- Task Provider ---
final firebaseServiceProvider =
    Provider<FirebaseService>((ref) => FirebaseService());

final taskListProvider = StateNotifierProvider<TaskNotifier, List<TaskModel>>(
  (ref) => TaskNotifier(ref.read(firebaseServiceProvider)),
);

class TaskNotifier extends StateNotifier<List<TaskModel>> {
  final FirebaseService _firebaseService;

  TaskNotifier(this._firebaseService)
      : super(LocalStorageService.getAllTasks());

  Future<void> addTask(TaskModel task) async {
    final newTask = task.copyWith(id: _uuid.v4());
    await LocalStorageService.saveTask(newTask);
    state = [...state, newTask];

    if (newTask.hasAlarm) {
      await NotificationService.scheduleTaskReminder(newTask);
    }

    await _firebaseService.syncTask(newTask);
  }

  Future<void> updateTask(TaskModel task) async {
    final updated = task.copyWith(updatedAt: DateTime.now());
    await LocalStorageService.saveTask(updated);
    state = [
      for (final t in state)
        if (t.id == updated.id) updated else t,
    ];

    if (updated.hasAlarm) {
      await NotificationService.scheduleTaskReminder(updated);
    } else {
      await NotificationService.cancelTaskReminder(updated.id);
    }

    await _firebaseService.syncTask(updated);
  }

  Future<void> deleteTask(String id) async {
    await LocalStorageService.deleteTask(id);
    await NotificationService.cancelTaskReminder(id);
    state = state.where((t) => t.id != id).toList();
    await _firebaseService.deleteRemoteTask(id);
  }

  Future<void> toggleComplete(String id) async {
    final task = state.firstWhere((t) => t.id == id);
    final updated = task.copyWith(
      isCompleted: !task.isCompleted,
      updatedAt: DateTime.now(),
    );
    await updateTask(updated);
  }

  List<TaskModel> getTasksForDate(DateTime date) {
    return state.where((task) {
      return task.dateTime.year == date.year &&
          task.dateTime.month == date.month &&
          task.dateTime.day == date.day;
    }).toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  List<TaskModel> getTasksByPriority() {
    return [...state]..sort((a, b) => b.priority.compareTo(a.priority));
  }

  List<TaskModel> get pendingTasks =>
      state.where((t) => !t.isCompleted).toList();

  List<TaskModel> get completedTasks =>
      state.where((t) => t.isCompleted).toList();

  void reorderTasks(int oldIndex, int newIndex) {
    final items = [...state];
    final item = items.removeAt(oldIndex);
    items.insert(newIndex, item);
    state = items;
  }
}

// --- AI Chat Provider ---
final aiServiceProvider = Provider<AiService>((ref) => AiService());

final chatMessagesProvider =
    StateNotifierProvider<ChatNotifier, List<ChatMessageModel>>(
  (ref) => ChatNotifier(ref.read(aiServiceProvider), ref),
);

class ChatNotifier extends StateNotifier<List<ChatMessageModel>> {
  final AiService _aiService;
  final Ref _ref;

  ChatNotifier(this._aiService, this._ref) : super([]);

  Future<void> sendMessage(String content) async {
    final userMessage = ChatMessageModel(
      id: _uuid.v4(),
      content: content,
      role: MessageRole.user,
      timestamp: DateTime.now(),
    );
    state = [...state, userMessage];

    final loadingMessage = ChatMessageModel(
      id: _uuid.v4(),
      content: '',
      role: MessageRole.assistant,
      timestamp: DateTime.now(),
      isLoading: true,
    );
    state = [...state, loadingMessage];

    final history = state
        .where((m) => !m.isLoading)
        .map((m) => {'role': m.role.name, 'content': m.content})
        .toList();

    final tasks = _ref.read(taskListProvider);

    final response = await _aiService.sendMessage(content, history, tasks);

    state = [
      ...state.where((m) => m.id != loadingMessage.id),
      ChatMessageModel(
        id: _uuid.v4(),
        content: response,
        role: MessageRole.assistant,
        timestamp: DateTime.now(),
      ),
    ];
  }

  void clearChat() {
    state = [];
  }
}

// --- Gamification Provider ---
final gamificationProvider =
    StateNotifierProvider<GamificationNotifier, GamificationModel>(
  (ref) => GamificationNotifier(),
);

class GamificationNotifier extends StateNotifier<GamificationModel> {
  GamificationNotifier() : super(LocalStorageService.getGamification());

  Future<void> onTaskCompleted() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    var newStreak = state.currentStreak;
    var tasksToday = state.tasksCompletedToday;

    if (state.lastCompletedDate != null) {
      final lastDate = DateTime(
        state.lastCompletedDate!.year,
        state.lastCompletedDate!.month,
        state.lastCompletedDate!.day,
      );
      final diff = today.difference(lastDate).inDays;

      if (diff == 0) {
        tasksToday++;
      } else if (diff == 1) {
        newStreak++;
        tasksToday = 1;
      } else {
        newStreak = 1;
        tasksToday = 1;
      }
    } else {
      newStreak = 1;
      tasksToday = 1;
    }

    var points = state.totalPoints + AppConstants.pointsPerTask;
    if (newStreak > 0 && newStreak % AppConstants.streakBonusThreshold == 0) {
      points += AppConstants.pointsPerStreak;
    }

    final totalCompleted = state.totalTasksCompleted + 1;
    final score = _calculateProductivityScore(
      totalCompleted,
      newStreak,
      tasksToday,
    );

    final updated = state.copyWith(
      totalPoints: points,
      currentStreak: newStreak,
      longestStreak:
          newStreak > state.longestStreak ? newStreak : state.longestStreak,
      tasksCompletedToday: tasksToday,
      totalTasksCompleted: totalCompleted,
      lastCompletedDate: now,
      productivityScore: score,
    );

    state = updated;
    await LocalStorageService.saveGamification(updated);
  }

  double _calculateProductivityScore(
    int totalCompleted,
    int streak,
    int todayCount,
  ) {
    final streakBonus = (streak * 2.0).clamp(0.0, 30.0);
    final dailyBonus = (todayCount * 5.0).clamp(0.0, 40.0);
    final totalBonus = (totalCompleted * 0.1).clamp(0.0, 30.0);
    return (streakBonus + dailyBonus + totalBonus).clamp(0.0, 100.0);
  }

  Future<void> resetDaily() async {
    final updated = state.copyWith(tasksCompletedToday: 0);
    state = updated;
    await LocalStorageService.saveGamification(updated);
  }
}

// --- Selected Date Provider ---
final selectedDateProvider = StateProvider<DateTime>(
  (ref) => DateTime.now(),
);

// --- Bottom Nav Provider ---
final bottomNavIndexProvider = StateProvider<int>((ref) => 0);
