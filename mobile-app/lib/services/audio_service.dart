import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_sound/flutter_sound.dart';
import 'package:just_audio/just_audio.dart';

import 'audio_service_io.dart' if (dart.library.html) 'audio_service_web.dart' as platform;

class AudioService {
  FlutterSoundRecorder? _recorder;
  final AudioPlayer _player = AudioPlayer();
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;
    if (!kIsWeb) {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
      _recorder = FlutterSoundRecorder();
      await _recorder!.openRecorder();
    }
    _isInitialized = true;
  }

  Future<void> dispose() async {
    await _recorder?.closeRecorder();
    await _player.dispose();
  }

  bool get supportsRecording => !kIsWeb;

  Future<void> startRecording() async {
    if (kIsWeb) {
      throw UnsupportedError('Microphone recording is not supported in the web app. Use text translation instead.');
    }
    if (!_isInitialized) {
      await init();
    }
    final recordPath = await platform.createTempAudioPath();
    await _recorder!.startRecorder(
      toFile: recordPath,
      codec: Codec.pcm16WAV,
      bitRate: 128000,
      sampleRate: 16000,
    );
  }

  Future<Uint8List> stopRecording() async {
    if (kIsWeb || _recorder == null) {
      return Uint8List(0);
    }
    if (!_recorder!.isRecording) {
      return Uint8List(0);
    }
    await _recorder!.stopRecorder();
    return platform.readRecordedBytes();
  }

  Future<void> playFromBase64(String base64Audio) async {
    final bytes = base64Decode(base64Audio);
    await platform.playBytes(_player, bytes);
  }

  Future<void> stopPlayback() async {
    await _player.stop();
  }

  bool get isRecording => _recorder?.isRecording ?? false;
}
