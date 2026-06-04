import 'dart:async';
import 'dart:typed_data';
import 'dart:io';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

class AudioService {
  final Record _recorder = Record();
  bool _isRunning = false;
  late Future<void> Function() _chunkLoop;

  Future<void> startSendingAudio(Function(Uint8List chunk) onChunk) async {
    if (!await _recorder.hasPermission()) return;

    _isRunning = true;

    // Continuously record small segments and send them as chunks.
    _chunkLoop = () async {
      while (_isRunning) {
        try {
          final dir = await getTemporaryDirectory();
          final filePath =
              '${dir.path}/segment_${DateTime.now().millisecondsSinceEpoch}.m4a';

          await _recorder.start(
            path: filePath,
            encoder: AudioEncoder.aacLc,
            bitRate: 16000,
            samplingRate: 16000,
          );

          // Record for a short duration to create a chunk
          await Future.delayed(Duration(milliseconds: 700));

          final recordedPath = await _recorder.stop();
          if (recordedPath == null) continue;

          final f = File(recordedPath);
          if (await f.exists()) {
            final bytes = await f.readAsBytes();
            onChunk(Uint8List.fromList(bytes));
            // Optionally delete chunk file
            try {
              await f.delete();
            } catch (_) {}
          }
        } catch (e) {
          // ignore and continue
        }
      }
    };

    // start loop (don't await)
    unawaited(_chunkLoop());
  }

  Future<void> stop() async {
    _isRunning = false;
    try {
      await _recorder.stop();
    } catch (_) {}
  }
}

// helper for unawaited futures to avoid analyzer warning
void unawaited(Future<void> f) {}
