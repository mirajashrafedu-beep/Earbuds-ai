import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/translation_provider.dart';

class HistoryScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TranslationProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Conversation History')),
      body: ListView.builder(
          itemCount: provider.history.length,
          itemBuilder: (_, i) {
            final t = provider.history[i];
            return ListTile(
              title: Text(t.translated),
              subtitle:
                  Text('${t.original} • ${t.sourceLang}->${t.targetLang}'),
              trailing: Text(
                  '${t.timestamp.hour}:${t.timestamp.minute.toString().padLeft(2, '0')}'),
            );
          }),
    );
  }
}
