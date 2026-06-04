import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:translation_earbuds/core/constants/supported_languages.dart';
import 'package:translation_earbuds/core/router/app_router.dart';
import 'package:translation_earbuds/providers/language_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languagesAsync = ref.watch(languageListProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Translation Earbuds'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Live translation in 100+ languages', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            Text('English, Hindi, Spanish, French, Arabic, Chinese, Japanese, Tamil, Bengali & 125 more.', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            Expanded(
              child: ListView(
                children: [
                  _buildActionCard(
                    context,
                    icon: Icons.record_voice_over,
                    title: 'Start translation',
                    subtitle: 'Record voice, translate, play audio, show subtitles.',
                    route: AppRoutes.translation,
                  ),
                  _buildActionCard(
                    context,
                    icon: Icons.bluetooth,
                    title: 'Bluetooth earbuds',
                    subtitle: 'Pair and connect your earbuds for low-latency audio.',
                    route: AppRoutes.bluetooth,
                  ),
                  _buildActionCard(
                    context,
                    icon: Icons.history,
                    title: 'Conversation history',
                    subtitle: 'Review recent translated sessions and replay audio.',
                    route: AppRoutes.history,
                  ),
                  const SizedBox(height: 16),
                  Text('Languages (${SupportedLanguages.count}+)', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: languagesAsync.when(
                        data: (languages) {
                          final preview = languages.take(12).map((language) => Chip(label: Text(language.name))).toList();
                          if (languages.length > 12) {
                            preview.add(Chip(label: Text('+${languages.length - 12} more')));
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${languages.length}+ languages supported',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Wrap(spacing: 8, runSpacing: 8, children: preview),
                            ],
                          );
                        },
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (error, stack) => Text('Unable to load languages', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.play_arrow),
        label: const Text('Go Live'),
        onPressed: () => Navigator.pushNamed(context, AppRoutes.translation),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, {required IconData icon, required String title, required String subtitle, required String route}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.12),
          child: Icon(icon, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleLarge),
        subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
        onTap: () => Navigator.pushNamed(context, route),
      ),
    );
  }
}
