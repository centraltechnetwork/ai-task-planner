// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gamification_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GamificationModelAdapter extends TypeAdapter<GamificationModel> {
  @override
  final int typeId = 1;

  @override
  GamificationModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GamificationModel(
      totalPoints: (fields[0] as int?) ?? 0,
      currentStreak: (fields[1] as int?) ?? 0,
      longestStreak: (fields[2] as int?) ?? 0,
      tasksCompletedToday: (fields[3] as int?) ?? 0,
      totalTasksCompleted: (fields[4] as int?) ?? 0,
      lastCompletedDate: fields[5] as DateTime?,
      productivityScore: (fields[6] as double?) ?? 0.0,
      achievements: (fields[7] as List?)?.cast<String>() ?? [],
    );
  }

  @override
  void write(BinaryWriter writer, GamificationModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.totalPoints)
      ..writeByte(1)
      ..write(obj.currentStreak)
      ..writeByte(2)
      ..write(obj.longestStreak)
      ..writeByte(3)
      ..write(obj.tasksCompletedToday)
      ..writeByte(4)
      ..write(obj.totalTasksCompleted)
      ..writeByte(5)
      ..write(obj.lastCompletedDate)
      ..writeByte(6)
      ..write(obj.productivityScore)
      ..writeByte(7)
      ..write(obj.achievements);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GamificationModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
