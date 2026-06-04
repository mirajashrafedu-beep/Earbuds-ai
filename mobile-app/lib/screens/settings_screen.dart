import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:translation_earbuds/app.dart';
import 'package:translation_earbuds/providers/language_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final sourceLanguage = ref.watch(selectedSourceLanguageProvider);
    final targetLanguage = ref.watch(selectedTargetLanguageProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text('Appearance', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ToggleButtons(
              borderRadius: BorderRadius.circular(12),
              isSelected: [themeMode == ThemeMode.light, themeMode == ThemeMode.dark, themeMode == ThemeMode.system],
              onPressed: (index) {
                ref.read(themeModeProvider.notifier).state =
                    index == 0 ? ThemeMode.light : index == 1 ? ThemeMode.dark : ThemeMode.system;
              },
              children: const [
                Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Light')),
                Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Dark')),
                Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('System')),
              ],
            ),
            const SizedBox(height: 24),
            Text('Translation settings', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ListTile(
              title: const Text('Source language'),
              subtitle: Text(sourceLanguage),
            ),
            ListTile(
              title: const Text('Target language'),
              subtitle: Text(targetLanguage),
            ),
            const SizedBox(height: 24),
            Text('Help & support', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Backend URL'),
                subtitle: Text(dotenv.env['API_BASE_URL'] ?? 'http://localhost:8000'),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.bug_report),
                title: const Text('Report an issue'),
                subtitle: const Text('Use the backend health and logs to diagnose issues.'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
