import '../models/task_model.dart';
import '../models/gamification_model.dart';

/// Firebase service abstraction.
/// Uses dummy/offline mode when Firebase is not configured.
class FirebaseService {
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    // Firebase initialization is handled in main.dart
    // This flag tracks whether Firebase is available
    try {
      // In production, Firebase.initializeApp() would be called in main.dart
      _isInitialized = false; // Set to true when Firebase is configured
    } catch (_) {
      _isInitialized = false;
    }
  }

  // Task sync operations
  Future<void> syncTask(TaskModel task) async {
    if (!_isInitialized) return;
    // In production:
    // await FirebaseFirestore.instance
    //     .collection(AppConstants.tasksCollection)
    //     .doc(task.id)
    //     .set(task.toMap());
  }

  Future<void> deleteRemoteTask(String taskId) async {
    if (!_isInitialized) return;
    // In production:
    // await FirebaseFirestore.instance
    //     .collection(AppConstants.tasksCollection)
    //     .doc(taskId)
    //     .delete();
  }

  Future<List<TaskModel>> fetchRemoteTasks(String userId) async {
    if (!_isInitialized) return [];
    // In production:
    // final snapshot = await FirebaseFirestore.instance
    //     .collection(AppConstants.tasksCollection)
    //     .where('userId', isEqualTo: userId)
    //     .get();
    // return snapshot.docs.map((doc) => TaskModel.fromMap(doc.data())).toList();
    return [];
  }

  // Gamification sync
  Future<void> syncGamification(
    String userId,
    GamificationModel model,
  ) async {
    if (!_isInitialized) return;
  }

  Future<GamificationModel?> fetchGamification(String userId) async {
    if (!_isInitialized) return null;
    return null;
  }

  // Real-time listeners
  Stream<List<TaskModel>> taskStream(String userId) {
    // Returns empty stream when not connected
    return Stream.value([]);
  }
}
