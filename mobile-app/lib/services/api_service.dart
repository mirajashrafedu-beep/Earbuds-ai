import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:translation_earbuds/core/constants/app_constants.dart';
import 'package:translation_earbuds/models/language_model.dart';

class ApiService {
  final Dio dio;
  final String baseUrl;

  ApiService({Dio? dioClient})
      : dio = dioClient ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 20),
            )),
        baseUrl = dotenv.env['API_BASE_URL'] ?? AppConstants.defaultApiBaseUrl;

  String _url(String path) => '$baseUrl$path';

  Future<List<LanguageModel>> fetchLanguages() async {
    final response = await dio.get(_url(AppConstants.apiLanguages));
    final data = response.data as Map<String, dynamic>;
    final languages = data['languages'] as List<dynamic>;
    return languages
        .map((item) => LanguageModel.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<Map<String, dynamic>> translateAudio(
    Uint8List audioBytes,
    String targetLanguage,
    String sourceLanguage,
  ) async {
    final formData = FormData.fromMap({
      'audio_file': MultipartFile.fromBytes(audioBytes, filename: 'speech.wav'),
      'target_language': targetLanguage,
      'source_language': sourceLanguage,
    });

    final response = await dio.post(
      _url(AppConstants.apiTranslateAudio),
      data: formData,
      options: Options(headers: {'Accept': 'application/json'}),
    );

    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> translateText(
    String text,
    String sourceLanguage,
    String targetLanguage,
  ) async {
    final response = await dio.post(
      _url(AppConstants.apiTranslate),
      data: {
        'text': text,
        'source_language': sourceLanguage,
        'target_language': targetLanguage,
      },
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> detectLanguage(String text) async {
    final response = await dio.post(
      _url(AppConstants.apiDetectLanguage),
      data: {'text': text},
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> textToSpeech(String text, String language) async {
    final response = await dio.post(
      _url(AppConstants.apiTextToSpeech),
      data: {
        'text': text,
        'language': language,
      },
    );
    return Map<String, dynamic>.from(response.data as Map);
  }
}
