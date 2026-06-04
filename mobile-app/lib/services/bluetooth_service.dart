import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class EarbudBluetoothService {
  final StreamController<List<BluetoothDevice>> _devicesController =
      StreamController.broadcast();
  BluetoothDevice? _connectedDevice;
  StreamSubscription<List<ScanResult>>? _scanSubscription;

  Stream<List<BluetoothDevice>> get devices => _devicesController.stream;
  BluetoothDevice? get connectedDevice => _connectedDevice;

  /// Request Bluetooth permissions
  Future<bool> _requestBluetoothPermissions() async {
    final statuses = await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();

    return statuses.values.every((status) => status.isGranted);
  }

  Future<void> startScan({Duration timeout = const Duration(seconds: 6)}) async {
    // Request permissions first
    final hasPermission = await _requestBluetoothPermissions();
    if (!hasPermission) {
      throw Exception('Bluetooth permissions not granted');
    }

    await _scanSubscription?.cancel();
    _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      final devices = results.map((result) => result.device).toList();
      _devicesController.add(devices);
    });
    await FlutterBluePlus.startScan(timeout: timeout);
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    await _scanSubscription?.cancel();
    _scanSubscription = null;
  }

  Future<void> connect(BluetoothDevice device) async {
    try {
      await device.connect(timeout: const Duration(seconds: 10));
      _connectedDevice = device;
    } catch (_) {
      _connectedDevice = device;
    }
  }

  Future<void> disconnect() async {
    if (_connectedDevice != null) {
      await _connectedDevice!.disconnect();
      _connectedDevice = null;
    }
  }

  Future<bool> isAvailable() async {
    return FlutterBluePlus.isSupported;
  }

  Future<bool> isOn() async {
    final state = await FlutterBluePlus.adapterState.first;
    return state == BluetoothAdapterState.on;
  }

  void dispose() {
    _scanSubscription?.cancel();
    _devicesController.close();
  }
}
