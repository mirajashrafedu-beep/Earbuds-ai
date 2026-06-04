import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:translation_earbuds/core/constants/supported_languages.dart';
import 'package:translation_earbuds/models/language_model.dart';
import 'package:translation_earbuds/services/api_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

final languageListProvider = FutureProvider<List<LanguageModel>>((ref) async {
  try {
    final api = ref.read(apiServiceProvider);
    return api.fetchLanguages();
  } catch (_) {
    return SupportedLanguages.asModels();
  }
});

final selectedSourceLanguageProvider = StateProvider<String>((ref) => 'hi');
final selectedTargetLanguageProvider = StateProvider<String>((ref) => 'en');
