// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'class_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ClassItemAdapter extends TypeAdapter<ClassItem> {
  @override
  final int typeId = 1;

  @override
  ClassItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ClassItem(
      course: fields[0] as String,
      day: fields[1] as String,
      time: fields[2] as String,
      room: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ClassItem obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.course)
      ..writeByte(1)
      ..write(obj.day)
      ..writeByte(2)
      ..write(obj.time)
      ..writeByte(3)
      ..write(obj.room);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClassItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
