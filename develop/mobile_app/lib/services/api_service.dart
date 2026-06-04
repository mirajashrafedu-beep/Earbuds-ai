import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl;
  ApiService({required this.baseUrl});

  Future<Map<String, dynamic>> translateText(
      String text, String source, String target) async {
    final uri = Uri.parse('$baseUrl/api/translate');
    debugPrint('[Flutter] POST $uri');

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'text': text,
        'source_language': source,
        'target_language': target,
      }),
    );

    debugPrint('[Flutter] HTTP ${response.statusCode}');
    if (response.statusCode != 200) {
      final message = response.body.isNotEmpty ? response.body : 'Unexpected server error';
      throw Exception('Translation failed: ${response.statusCode} $message');
    }

    final body = jsonDecode(response.body);
    if (body is! Map<String, dynamic>) {
      throw Exception('Invalid response format from backend');
    }

    return body;
  }
}
