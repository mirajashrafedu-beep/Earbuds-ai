import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:translation_earbuds/core/constants/app_constants.dart';
import 'package:translation_earbuds/models/translation_event.dart';

class WebSocketService {
  WebSocket? _socket;
  final StreamController<TranslationEvent> _eventController = StreamController.broadcast();

  Stream<TranslationEvent> get events => _eventController.stream;

  Future<void> connect() async {
    if (_socket != null) {
      return;
    }

    final wsUrl = dotenv.env['WS_URL'] ??
        (dotenv.env['API_BASE_URL'] != null
            ? '${dotenv.env['API_BASE_URL']!.replaceAll('http://', 'ws://').replaceAll('https://', 'wss://')}/api/ws/translate'
            : AppConstants.websocketUrl);

    _socket = await WebSocket.connect(wsUrl);
    _socket!.listen(
      _onMessage,
      onDone: _onDone,
      onError: _onError,
      cancelOnError: true,
    );
  }

  void _onMessage(dynamic data) {
    final jsonMap = jsonDecode(data as String) as Map<String, dynamic>;
    final event = TranslationEvent.fromJson(jsonMap);
    _eventController.add(event);
  }

  void _onDone() {
    _eventController.add(TranslationEvent(type: 'connection_closed', payload: {}));
    _socket = null;
  }

  void _onError(dynamic error) {
    _eventController.add(
      TranslationEvent(type: 'connection_error', payload: {'error': error.toString()}),
    );
  }

  Future<void> sendAudioChunk(Uint8List chunk) async {
    if (_socket == null) {
      await connect();
    }
    _socket?.add(jsonEncode({
      'type': 'audio_chunk',
      'audio_data': base64Encode(chunk),
    }));
  }

  Future<void> sendSessionStart(String sourceLanguage, String targetLanguage) async {
    if (_socket == null) {
      await connect();
    }
    _socket?.add(jsonEncode({
      'type': 'start_session',
      'source_language': sourceLanguage,
      'target_language': targetLanguage,
    }));
  }

  Future<void> sendSessionEnd() async {
    _socket?.add(jsonEncode({'type': 'end_session'}));
  }

  Future<void> disconnect() async {
    await _socket?.close();
    _socket = null;
  }
}
