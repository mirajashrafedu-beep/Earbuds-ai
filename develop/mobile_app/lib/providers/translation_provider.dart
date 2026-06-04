import 'package:flutter/material.dart';
import '../models/translation.dart';
import '../services/api_service.dart';

class TranslationProvider extends ChangeNotifier {
  final String backendUrl = 'http://localhost:8000';
  late final ApiService api;

  bool isLoading = false;
  String inputText = '';
  String translatedText = '';
  String errorMessage = '';

  List<Translation> history = [];
  final List<Map<String, String>> supportedLanguages = [
    {'code': 'en', 'name': 'English'},
    {'code': 'hi', 'name': 'Hindi'},
    {'code': 'es', 'name': 'Spanish'},
    {'code': 'fr', 'name': 'French'},
  ];

  TranslationProvider() {
    api = ApiService(baseUrl: backendUrl);
  }

  Future<void> translateText({
    required String text,
    String source = 'en',
    String target = 'hi',
  }) async {
    if (text.trim().isEmpty) {
      errorMessage = 'Please enter text to translate.';
      translatedText = '';
      notifyListeners();
      return;
    }

    isLoading = true;
    errorMessage = '';
    translatedText = '';
    notifyListeners();

    debugPrint('[Flutter] translateText request: source=$source target=$target text=${text.length} chars');

    try {
      final result = await api.translateText(text, source, target);
      debugPrint('[Flutter] translateText response: $result');

      if (result['success'] == true && result['translated_text'] != null) {
        translatedText = result['translated_text'] as String;
      } else {
        errorMessage = result['error']?.toString() ?? 'Unexpected backend response.';
      }
    } catch (e) {
      debugPrint('[Flutter] translateText error: $e');
      errorMessage = 'Translation failed. Check backend and network.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void updateInputText(String text) {
    inputText = text;
    notifyListeners();
  }

  void addToHistory(String sourceText, String translated, String sourceLang, String targetLang) {
    history.insert(
      0,
      Translation(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        original: sourceText,
        translated: translated,
        sourceLang: sourceLang,
        targetLang: targetLang,
      ),
    );
    notifyListeners();
  }
}
