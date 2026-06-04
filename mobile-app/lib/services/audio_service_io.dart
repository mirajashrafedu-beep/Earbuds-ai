import 'dart:io';
import 'dart:typed_data';

import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

String? _recordPath;

Future<String> createTempAudioPath() async {
  final directory = await getTemporaryDirectory();
  _recordPath = '${directory.path}/translation_audio.wav';
  return _recordPath!;
}

Future<Uint8List> readRecordedBytes() async {
  final path = _recordPath;
  if (path == null) {
    return Uint8List(0);
  }
  final file = File(path);
  if (!await file.exists()) {
    return Uint8List(0);
  }
  return file.readAsBytes();
}

Future<void> playBytes(AudioPlayer player, Uint8List bytes) async {
  final directory = await getTemporaryDirectory();
  final file = File('${directory.path}/translated_audio.mp3');
  await file.writeAsBytes(bytes, flush: true);
  await player.setFilePath(file.path);
  await player.play();
}
