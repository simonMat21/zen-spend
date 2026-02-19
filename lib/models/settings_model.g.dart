// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_model.dart';

class SettingsModelAdapter extends TypeAdapter<SettingsModel> {
  @override
  final int typeId = 2;

  @override
  SettingsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return SettingsModel(
      isDarkMode: fields[0] as bool? ?? false,
      totalBalance: fields[1] as double? ?? 0.0,
      lastAutomationCheck: fields[2] as DateTime?,
      tags: (fields[3] as List?)?.cast<String>(),
      people: (fields[4] as List?)?.cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, SettingsModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.isDarkMode)
      ..writeByte(1)
      ..write(obj.totalBalance)
      ..writeByte(2)
      ..write(obj.lastAutomationCheck)
      ..writeByte(3)
      ..write(obj.tags)
      ..writeByte(4)
      ..write(obj.people);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
