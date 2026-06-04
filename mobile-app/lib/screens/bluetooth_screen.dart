import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:translation_earbuds/providers/bluetooth_provider.dart';

class BluetoothScreen extends ConsumerWidget {
  const BluetoothScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devicesAsync = ref.watch(bluetoothDevicesProvider);
    final connectedDevice = ref.watch(connectedBluetoothProvider);
    final isLoading = ref.watch(bluetoothLoadingProvider);
    final error = ref.watch(bluetoothErrorProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bluetooth earbuds'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.bluetooth_audio),
                title: const Text('Earbuds connection'),
                subtitle: Text(
                  connectedDevice != null
                      ? (connectedDevice.platformName.isNotEmpty
                          ? connectedDevice.platformName
                          : 'Connected device')
                      : 'Not paired',
                ),
                trailing: connectedDevice != null ? const Icon(Icons.check_circle, color: Colors.green) : const Icon(Icons.error, color: Colors.orange),
              ),
            ),
            const SizedBox(height: 16),
            if (error != null)
              Card(
                color: Colors.red.shade100,
                child: ListTile(
                  title: const Text('Bluetooth error'),
                  subtitle: Text(error),
                ),
              ),
            Expanded(
              child: devicesAsync.when(
                data: (devices) {
                  if (devices.isEmpty) {
                    return const Center(child: Text('No earbuds found yet. Make sure your device is discoverable.'));
                  }
                  return ListView.builder(
                    itemCount: devices.length,
                    itemBuilder: (context, index) {
                      final device = devices[index];
                      return Card(
                        child: ListTile(
                          title: Text(
                            device.platformName.isNotEmpty ? device.platformName : 'Unknown device',
                          ),
                          subtitle: Text(device.remoteId.str),
                          trailing: ElevatedButton(
                            onPressed: () async {
                              ref.read(bluetoothLoadingProvider.notifier).state = true;
                              try {
                                await ref.read(bluetoothServiceProvider).connect(device);
                                ref.read(connectedBluetoothProvider.notifier).state = device;
                                ref.read(bluetoothErrorProvider.notifier).state = null;
                              } catch (error) {
                                ref.read(bluetoothErrorProvider.notifier).state = error.toString();
                              } finally {
                                ref.read(bluetoothLoadingProvider.notifier).state = false;
                              }
                            },
                            child: const Text('Connect'),
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(child: Text('Unable to scan devices: $error')),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.refresh),
        label: Text(isLoading ? 'Refreshing' : 'Rescan'),
        onPressed: () async {
          await ref.read(bluetoothServiceProvider).startScan();
        },
      ),
    );
  }
}
