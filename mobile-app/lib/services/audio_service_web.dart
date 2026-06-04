import 'dart:typed_data';

import 'package:just_audio/just_audio.dart';

Future<String> createTempAudioPath() async {
  throw UnsupportedError('Recording is not available on web.');
}

Future<Uint8List> readRecordedBytes() async => Uint8List(0);

Future<void> playBytes(AudioPlayer player, Uint8List bytes) async {
  await player.setAudioSource(
    AudioSource.uri(Uri.dataFromBytes(bytes, mimeType: 'audio/mpeg')),
  );
  await player.play();
}
