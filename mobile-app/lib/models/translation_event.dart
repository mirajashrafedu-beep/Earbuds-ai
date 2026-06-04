class TranslationEvent {
  final String type;
  final Map<String, dynamic> payload;

  TranslationEvent({required this.type, required this.payload});

  factory TranslationEvent.fromJson(Map<String, dynamic> json) {
    return TranslationEvent(
      type: json['type'] as String,
      payload: Map<String, dynamic>.from(json['payload'] as Map),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'payload': payload,
    };
  }
}
