import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:translation_earbuds/services/bluetooth_service.dart';

final bluetoothServiceProvider = Provider<EarbudBluetoothService>((ref) {
  return EarbudBluetoothService();
});

final bluetoothDevicesProvider = StreamProvider<List<BluetoothDevice>>((ref) {
  if (kIsWeb) {
    return Stream.value(const <BluetoothDevice>[]);
  }
  final service = ref.read(bluetoothServiceProvider);
  ref.onDispose(service.dispose);
  service.startScan();
  return service.devices;
});

final connectedBluetoothProvider = StateProvider<BluetoothDevice?>((ref) => null);
final bluetoothLoadingProvider = StateProvider<bool>((ref) => false);
final bluetoothErrorProvider = StateProvider<String?>((ref) => null);
