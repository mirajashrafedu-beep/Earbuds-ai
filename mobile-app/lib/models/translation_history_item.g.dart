// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'translation_history_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TranslationHistoryItemAdapter
    extends TypeAdapter<TranslationHistoryItem> {
  @override
  final int typeId = 0;

  @override
  TranslationHistoryItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TranslationHistoryItem(
      id: fields[0] as String,
      timestamp: fields[1] as DateTime,
      sourceText: fields[2] as String,
      translatedText: fields[3] as String,
      sourceLanguage: fields[4] as String,
      targetLanguage: fields[5] as String,
      audioBase64: fields[6] as String,
      fromBluetooth: fields[7] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, TranslationHistoryItem obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.sourceText)
      ..writeByte(3)
      ..write(obj.translatedText)
      ..writeByte(4)
      ..write(obj.sourceLanguage)
      ..writeByte(5)
      ..write(obj.targetLanguage)
      ..writeByte(6)
      ..write(obj.audioBase64)
      ..writeByte(7)
      ..write(obj.fromBluetooth);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TranslationHistoryItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
