import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'gamification_model.g.dart';

@HiveType(typeId: 1)
class GamificationModel extends Equatable {
  @HiveField(0)
  final int totalPoints;

  @HiveField(1)
  final int currentStreak;

  @HiveField(2)
  final int longestStreak;

  @HiveField(3)
  final int tasksCompletedToday;

  @HiveField(4)
  final int totalTasksCompleted;

  @HiveField(5)
  final DateTime? lastCompletedDate;

  @HiveField(6)
  final double productivityScore;

  @HiveField(7)
  final List<String> achievements;

  const GamificationModel({
    this.totalPoints = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.tasksCompletedToday = 0,
    this.totalTasksCompleted = 0,
    this.lastCompletedDate,
    this.productivityScore = 0.0,
    this.achievements = const [],
  });

  GamificationModel copyWith({
    int? totalPoints,
    int? currentStreak,
    int? longestStreak,
    int? tasksCompletedToday,
    int? totalTasksCompleted,
    DateTime? lastCompletedDate,
    double? productivityScore,
    List<String>? achievements,
  }) {
    return GamificationModel(
      totalPoints: totalPoints ?? this.totalPoints,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      tasksCompletedToday: tasksCompletedToday ?? this.tasksCompletedToday,
      totalTasksCompleted: totalTasksCompleted ?? this.totalTasksCompleted,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
      productivityScore: productivityScore ?? this.productivityScore,
      achievements: achievements ?? this.achievements,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'totalPoints': totalPoints,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'tasksCompletedToday': tasksCompletedToday,
      'totalTasksCompleted': totalTasksCompleted,
      'lastCompletedDate': lastCompletedDate?.toIso8601String(),
      'productivityScore': productivityScore,
      'achievements': achievements,
    };
  }

  factory GamificationModel.fromMap(Map<String, dynamic> map) {
    return GamificationModel(
      totalPoints: (map['totalPoints'] as int?) ?? 0,
      currentStreak: (map['currentStreak'] as int?) ?? 0,
      longestStreak: (map['longestStreak'] as int?) ?? 0,
      tasksCompletedToday: (map['tasksCompletedToday'] as int?) ?? 0,
      totalTasksCompleted: (map['totalTasksCompleted'] as int?) ?? 0,
      lastCompletedDate: map['lastCompletedDate'] != null
          ? DateTime.parse(map['lastCompletedDate'] as String)
          : null,
      productivityScore: (map['productivityScore'] as num?)?.toDouble() ?? 0.0,
      achievements: (map['achievements'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  String get level {
    if (totalPoints < 100) return 'Beginner';
    if (totalPoints < 500) return 'Intermediate';
    if (totalPoints < 1000) return 'Advanced';
    if (totalPoints < 5000) return 'Expert';
    return 'Master';
  }

  double get levelProgress {
    if (totalPoints < 100) return totalPoints / 100;
    if (totalPoints < 500) return (totalPoints - 100) / 400;
    if (totalPoints < 1000) return (totalPoints - 500) / 500;
    if (totalPoints < 5000) return (totalPoints - 1000) / 4000;
    return 1.0;
  }

  @override
  List<Object?> get props => [
        totalPoints,
        currentStreak,
        longestStreak,
        tasksCompletedToday,
        totalTasksCompleted,
        lastCompletedDate,
        productivityScore,
        achievements,
      ];
}
