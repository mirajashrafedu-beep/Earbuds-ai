import 'package:flutter/material.dart';

class SubtitlesPanel extends StatelessWidget {
  final String subtitles;

  const SubtitlesPanel({super.key, required this.subtitles});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Live subtitles', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              subtitles.isNotEmpty ? subtitles : 'Subtitles appear here while you speak.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
