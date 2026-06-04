import 'package:hive/hive.dart';

part 'translation_history_item.g.dart';

@HiveType(typeId: 0)
class TranslationHistoryItem {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final DateTime timestamp;
  
  @HiveField(2)
  final String sourceText;
  
  @HiveField(3)
  final String translatedText;
  
  @HiveField(4)
  final String sourceLanguage;
  
  @HiveField(5)
  final String targetLanguage;
  
  @HiveField(6)
  final String audioBase64;
  
  @HiveField(7)
  final bool fromBluetooth;

  TranslationHistoryItem({
    required this.id,
    required this.timestamp,
    required this.sourceText,
    required this.translatedText,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.audioBase64,
    this.fromBluetooth = false,
  });

  factory TranslationHistoryItem.fromJson(Map<String, dynamic> json) {
    return TranslationHistoryItem(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      sourceText: json['sourceText'] as String,
      translatedText: json['translatedText'] as String,
      sourceLanguage: json['sourceLanguage'] as String,
      targetLanguage: json['targetLanguage'] as String,
      audioBase64: json['audioBase64'] as String,
      fromBluetooth: json['fromBluetooth'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'sourceText': sourceText,
      'translatedText': translatedText,
      'sourceLanguage': sourceLanguage,
      'targetLanguage': targetLanguage,
      'audioBase64': audioBase64,
      'fromBluetooth': fromBluetooth,
    };
  }
}
