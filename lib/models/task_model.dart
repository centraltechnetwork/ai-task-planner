import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final DateTime dateTime;

  @HiveField(4)
  final int priority;

  @HiveField(5)
  final String category;

  @HiveField(6)
  final bool isCompleted;

  @HiveField(7)
  final bool hasAlarm;

  @HiveField(8)
  final String? alarmTone;

  @HiveField(9)
  final bool repeatAlarm;

  @HiveField(10)
  final bool persistentAlarm;

  @HiveField(11)
  final DateTime createdAt;

  @HiveField(12)
  final DateTime updatedAt;

  @HiveField(13)
  final String? userId;

  @HiveField(14)
  final int? snoozeMinutes;

  const TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.dateTime,
    this.priority = 1,
    this.category = 'Other',
    this.isCompleted = false,
    this.hasAlarm = false,
    this.alarmTone,
    this.repeatAlarm = false,
    this.persistentAlarm = false,
    required this.createdAt,
    required this.updatedAt,
    this.userId,
    this.snoozeMinutes,
  });

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dateTime,
    int? priority,
    String? category,
    bool? isCompleted,
    bool? hasAlarm,
    String? alarmTone,
    bool? repeatAlarm,
    bool? persistentAlarm,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userId,
    int? snoozeMinutes,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
      hasAlarm: hasAlarm ?? this.hasAlarm,
      alarmTone: alarmTone ?? this.alarmTone,
      repeatAlarm: repeatAlarm ?? this.repeatAlarm,
      persistentAlarm: persistentAlarm ?? this.persistentAlarm,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dateTime': dateTime.toIso8601String(),
      'priority': priority,
      'category': category,
      'isCompleted': isCompleted,
      'hasAlarm': hasAlarm,
      'alarmTone': alarmTone,
      'repeatAlarm': repeatAlarm,
      'persistentAlarm': persistentAlarm,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'userId': userId,
      'snoozeMinutes': snoozeMinutes,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      dateTime: DateTime.parse(map['dateTime'] as String),
      priority: (map['priority'] as int?) ?? 1,
      category: (map['category'] as String?) ?? 'Other',
      isCompleted: (map['isCompleted'] as bool?) ?? false,
      hasAlarm: (map['hasAlarm'] as bool?) ?? false,
      alarmTone: map['alarmTone'] as String?,
      repeatAlarm: (map['repeatAlarm'] as bool?) ?? false,
      persistentAlarm: (map['persistentAlarm'] as bool?) ?? false,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      userId: map['userId'] as String?,
      snoozeMinutes: map['snoozeMinutes'] as int?,
    );
  }

  String get priorityLabel {
    switch (priority) {
      case 0:
        return 'Low';
      case 1:
        return 'Medium';
      case 2:
        return 'High';
      case 3:
        return 'Urgent';
      default:
        return 'Medium';
    }
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        dateTime,
        priority,
        category,
        isCompleted,
        hasAlarm,
        alarmTone,
        repeatAlarm,
        persistentAlarm,
        createdAt,
        updatedAt,
        userId,
        snoozeMinutes,
      ];
}
