import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:translation_earbuds/models/translation_history_item.dart';
import 'package:translation_earbuds/providers/history_provider.dart';
import 'package:translation_earbuds/providers/language_provider.dart';
import 'package:translation_earbuds/services/api_service.dart';
import 'package:translation_earbuds/services/audio_service.dart';
import 'package:translation_earbuds/services/history_service.dart';
import 'package:translation_earbuds/services/websocket_service.dart';

class TranslationState {
  final bool isRecording;
  final bool isLoading;
  final bool isPlaying;
  final String sourceText;
  final String translatedText;
  final String subtitles;
  final String error;
  final bool connectedToWebSocket;

  TranslationState({
    this.isRecording = false,
    this.isLoading = false,
    this.isPlaying = false,
    this.sourceText = '',
    this.translatedText = '',
    this.subtitles = '',
    this.error = '',
    this.connectedToWebSocket = false,
  });

  TranslationState copyWith({
    bool? isRecording,
    bool? isLoading,
    bool? isPlaying,
    String? sourceText,
    String? translatedText,
    String? subtitles,
    String? error,
    bool? connectedToWebSocket,
  }) {
    return TranslationState(
      isRecording: isRecording ?? this.isRecording,
      isLoading: isLoading ?? this.isLoading,
      isPlaying: isPlaying ?? this.isPlaying,
      sourceText: sourceText ?? this.sourceText,
      translatedText: translatedText ?? this.translatedText,
      subtitles: subtitles ?? this.subtitles,
      error: error ?? this.error,
      connectedToWebSocket: connectedToWebSocket ?? this.connectedToWebSocket,
    );
  }
}

class TranslationNotifier extends StateNotifier<TranslationState> {
  final ApiService _apiService;
  final AudioService _audioService;
  final WebSocketService _webSocketService;
  final HistoryService _historyService;
  StreamSubscription? _socketSubscription;

  TranslationNotifier(
    this._apiService,
    this._audioService,
    this._webSocketService,
    this._historyService,
  ) : super(TranslationState()) {
    _listenToWebSocket();
  }

  void _listenToWebSocket() {
    _socketSubscription = _webSocketService.events.listen((event) {
      switch (event.type) {
        case 'transcription':
          state = state.copyWith(sourceText: event.payload['text'] as String? ?? state.sourceText, subtitles: event.payload['text'] as String? ?? state.subtitles);
          break;
        case 'translation':
          state = state.copyWith(translatedText: event.payload['translated_text'] as String? ?? state.translatedText);
          break;
        case 'audio':
          final audioData = event.payload['audio_data'] as String?;
          if (audioData != null) {
            playTranslatedAudio(audioData);
          }
          break;
        case 'session_started':
          state = state.copyWith(connectedToWebSocket: true);
          break;
        case 'connection_error':
          state = state.copyWith(error: event.payload['error'] as String? ?? 'Socket error');
          break;
        case 'connection_closed':
          state = state.copyWith(connectedToWebSocket: false);
          break;
      }
    });
  }

  Future<void> startRecording() async {
    state = state.copyWith(isRecording: true, error: '');
    try {
      await _audioService.init();
      await _audioService.startRecording();
    } catch (error) {
      state = state.copyWith(isRecording: false, error: error.toString());
    }
  }

  Future<void> translateTextInput({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    if (text.trim().isEmpty) {
      state = state.copyWith(error: 'Enter text to translate.');
      return;
    }

    state = state.copyWith(isLoading: true, error: '');
    try {
      final response = await _apiService.translateText(text, sourceLanguage, targetLanguage);
      final translatedText = response['translated_text'] as String? ?? '';
      final sourceText = text;

      state = state.copyWith(
        sourceText: sourceText,
        translatedText: translatedText,
        subtitles: translatedText,
        isLoading: false,
      );

      final tts = await _apiService.textToSpeech(translatedText, targetLanguage);
      final audioBase64 = tts['audio_data'] as String? ?? '';
      if (audioBase64.isNotEmpty) {
        await playTranslatedAudio(audioBase64);
      }

      await _saveHistory(sourceText, translatedText, sourceLanguage, targetLanguage, audioBase64);
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error.toString());
    }
  }

  Future<void> stopRecording({required String sourceLanguage, required String targetLanguage}) async {
    state = state.copyWith(isRecording: false, isLoading: true, error: '');
    try {
      final audioBytes = await _audioService.stopRecording();
      if (audioBytes.isEmpty) {
        throw Exception('Audio capture failed');
      }

      final webSocketAvailable = await _tryConnectWebSocket();
      if (webSocketAvailable) {
        await _webSocketService.sendSessionStart(sourceLanguage, targetLanguage);
        await _webSocketService.sendAudioChunk(audioBytes);
        await _webSocketService.sendSessionEnd();
        state = state.copyWith(isLoading: false);
        return;
      }

      final response = await _apiService.translateAudio(audioBytes, targetLanguage, sourceLanguage);
      final translatedText = response['translated_text'] as String? ?? '';
      final sourceText = response['original_text'] as String? ?? '';
      final audioBase64 = response['audio_data'] as String? ?? '';

      state = state.copyWith(
        sourceText: sourceText,
        translatedText: translatedText,
        subtitles: translatedText,
        isLoading: false,
      );

      if (audioBase64.isNotEmpty) {
        await playTranslatedAudio(audioBase64);
      }

      await _saveHistory(sourceText, translatedText, sourceLanguage, targetLanguage, audioBase64);
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error.toString());
    }
  }

  Future<bool> _tryConnectWebSocket() async {
    try {
      await _webSocketService.connect();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> playTranslatedAudio(String base64Audio) async {
    state = state.copyWith(isPlaying: true);
    try {
      await _audioService.playFromBase64(base64Audio);
    } catch (error) {
      state = state.copyWith(error: error.toString());
    } finally {
      state = state.copyWith(isPlaying: false);
    }
  }

  Future<void> _saveHistory(
    String sourceText,
    String translatedText,
    String sourceLanguage,
    String targetLanguage,
    String audioBase64,
  ) async {
    final item = TranslationHistoryItem(
      id: const Uuid().v4(),
      timestamp: DateTime.now(),
      sourceText: sourceText,
      translatedText: translatedText,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
      audioBase64: audioBase64,
      fromBluetooth: false,
    );
    await _historyService.saveSession(item);
  }

  @override
  void dispose() {
    _socketSubscription?.cancel();
    super.dispose();
  }
}

final translationProvider = StateNotifierProvider<TranslationNotifier, TranslationState>((ref) {
  final apiService = ref.read(apiServiceProvider);
  final audioService = AudioService();
  final websocketService = WebSocketService();
  final historyService = ref.read(historyServiceProvider);
  return TranslationNotifier(apiService, audioService, websocketService, historyService);
});
