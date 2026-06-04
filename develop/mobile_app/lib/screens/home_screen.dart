import 'package:flutter/material.dart';
import 'translation_screen.dart';
import 'settings_screen.dart';
import 'bluetooth_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('AI Earbuds')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton.icon(
              icon: Icon(Icons.mic),
              label: Text('Start Translation'),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => TranslationScreen())),
            ),
            SizedBox(height: 12),
            ElevatedButton.icon(
                icon: Icon(Icons.bluetooth),
                label: Text('Bluetooth'),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => BluetoothScreen()))),
            SizedBox(height: 12),
            ElevatedButton.icon(
                icon: Icon(Icons.history),
                label: Text('History'),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => HistoryScreen()))),
            Spacer(),
            ElevatedButton.icon(
                icon: Icon(Icons.settings),
                label: Text('Settings'),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => SettingsScreen()))),
          ],
        ),
      ),
    );
  }
}
