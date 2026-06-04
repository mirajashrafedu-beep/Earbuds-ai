import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/translation_provider.dart';

class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TranslationProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text('Settings')),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          SwitchListTile(
            title: Text('Dark Mode'),
            value: provider.isDarkMode,
            onChanged: (_) {
              provider.toggleDarkMode();
            },
          ),
          ListTile(
            title: Text('Backend URL'),
            subtitle: Text(provider.backendUrl),
          ),
          ListTile(
            title: Text('Supported languages'),
            subtitle: Text(
              provider.supportedLanguages.map((l) => l['name']).join(', '),
            ),
          ),
        ],
      ),
    );
  }
}
