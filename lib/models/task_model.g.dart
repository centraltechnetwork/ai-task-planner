// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 0;

  @override
  TaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: (fields[2] as String?) ?? '',
      dateTime: fields[3] as DateTime,
      priority: (fields[4] as int?) ?? 1,
      category: (fields[5] as String?) ?? 'Other',
      isCompleted: (fields[6] as bool?) ?? false,
      hasAlarm: (fields[7] as bool?) ?? false,
      alarmTone: fields[8] as String?,
      repeatAlarm: (fields[9] as bool?) ?? false,
      persistentAlarm: (fields[10] as bool?) ?? false,
      createdAt: fields[11] as DateTime,
      updatedAt: fields[12] as DateTime,
      userId: fields[13] as String?,
      snoozeMinutes: fields[14] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.dateTime)
      ..writeByte(4)
      ..write(obj.priority)
      ..writeByte(5)
      ..write(obj.category)
      ..writeByte(6)
      ..write(obj.isCompleted)
      ..writeByte(7)
      ..write(obj.hasAlarm)
      ..writeByte(8)
      ..write(obj.alarmTone)
      ..writeByte(9)
      ..write(obj.repeatAlarm)
      ..writeByte(10)
      ..write(obj.persistentAlarm)
      ..writeByte(11)
      ..write(obj.createdAt)
      ..writeByte(12)
      ..write(obj.updatedAt)
      ..writeByte(13)
      ..write(obj.userId)
      ..writeByte(14)
      ..write(obj.snoozeMinutes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
