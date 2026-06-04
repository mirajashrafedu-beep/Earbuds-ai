import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:translation_earbuds/providers/history_provider.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversation history'),
      ),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Failed to load history: $error')),
        data: (history) {
          if (history.isEmpty) {
            return const Center(child: Text('No translation history yet. Start a session first.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: history.length,
            itemBuilder: (context, index) {
              final item = history[index];
              return Card(
                child: ListTile(
                  title: Text(item.translatedText, style: Theme.of(context).textTheme.titleMedium),
                  subtitle: Text(
                    '${item.sourceText}\n${item.sourceLanguage.toUpperCase()} → ${item.targetLanguage.toUpperCase()}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(timeAgo(item.timestamp)),
                  isThreeLine: true,
                  onTap: () async {
                    // TODO: optionally replay translated audio
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  String timeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 1) return '${difference.inMinutes} min ago';
    if (difference.inDays < 1) return '${difference.inHours} hrs ago';
    return '${difference.inDays} days ago';
  }
}
