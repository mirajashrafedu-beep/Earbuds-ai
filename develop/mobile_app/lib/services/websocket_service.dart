import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:web_socket_channel/io.dart';

class WebSocketService {
  final String url;
  IOWebSocketChannel? _channel;
  StreamSubscription? _sub;
  bool get isConnected => _channel != null;
  void Function(dynamic message)? onMessage;

  WebSocketService(this.url);

  Future<void> connect() async {
    _channel = IOWebSocketChannel.connect(Uri.parse(url));
    _sub = _channel!.stream.listen((message) {
      if (onMessage != null) onMessage!(message);
    }, onDone: () {
      _channel = null;
    }, onError: (err) {
      _channel = null;
    });
  }

  void send(String text) {
    _channel?.sink.add(text);
  }

  void sendJson(Map<String, dynamic> data) {
    send(jsonEncode(data));
  }

  void sendBinary(Uint8List bytes) {
    _channel?.sink.add(bytes);
  }

  Future<void> disconnect() async {
    await _sub?.cancel();
    await _channel?.sink.close();
    _channel = null;
  }
}
