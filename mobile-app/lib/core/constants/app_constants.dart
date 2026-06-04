import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  static const String appName = 'Translation Earbuds';
  static const String defaultApiBaseUrl = 'http://localhost:8000';
  static const String defaultWebSocketUrl =
      'ws://localhost:8000/api/ws/translate';

  static String get apiBaseUrl {
    return dotenv.env['API_BASE_URL'] ?? defaultApiBaseUrl;
  }

  static String get websocketUrl {
    return dotenv.env['WS_URL'] ?? defaultWebSocketUrl;
  }

  // API endpoints
  static const String apiHealth = '/api/health';
  static const String apiLanguages = '/api/languages';
  static const String apiTranslate = '/api/translate';
  static const String apiSpeechToText = '/api/speech-to-text';
  static const String apiTextToSpeech = '/api/text-to-speech';
  static const String apiTranslateAudio = '/api/translate-audio';
  static const String apiDetectLanguage = '/api/detect-language';
}
