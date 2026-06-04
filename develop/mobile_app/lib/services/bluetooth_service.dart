import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BluetoothService {
  Stream<ScanResult> scan() =>
      FlutterBluePlus.scanResults.expand((r) => r).asBroadcastStream();

  Future<void> startScan() async {
    await FlutterBluePlus.startScan(timeout: Duration(seconds: 5));
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
  }

  Future<void> connect(dynamic device) async {
    if (device != null) {
      try {
        await device.connect();
      } catch (_) {}
    }
  }
}
