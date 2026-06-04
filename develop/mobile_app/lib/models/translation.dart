class Translation {
  final String id;
  final String original;
  final String translated;
  final String sourceLang;
  final String targetLang;
  final DateTime timestamp;

  Translation({required this.id, required this.original, required this.translated, required this.sourceLang, required this.targetLang, DateTime? timestamp}) : this.timestamp = timestamp ?? DateTime.now();

  Map<String,dynamic> toJson() => {
    'id': id,
    'original': original,
    'translated': translated,
    'source': sourceLang,
    'target': targetLang,
    'timestamp': timestamp.toIso8601String()
  };
}
