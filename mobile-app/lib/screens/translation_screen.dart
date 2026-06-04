import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:translation_earbuds/models/language_model.dart';
import 'package:translation_earbuds/providers/language_provider.dart';
import 'package:translation_earbuds/providers/translation_provider.dart';
import 'package:translation_earbuds/widgets/error_banner.dart';
import 'package:translation_earbuds/widgets/loading_overlay.dart';
import 'package:translation_earbuds/widgets/language_picker_field.dart';
import 'package:translation_earbuds/widgets/subtitles_panel.dart';

class TranslationScreen extends ConsumerStatefulWidget {
  const TranslationScreen({super.key});

  @override
  TranslationScreenState createState() => TranslationScreenState();
}

class TranslationScreenState extends ConsumerState<TranslationScreen> {
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final languagesAsync = ref.watch(languageListProvider);
    final translationState = ref.watch(translationProvider);
    final translationNotifier = ref.read(translationProvider.notifier);
    final sourceLanguage = ref.watch(selectedSourceLanguageProvider);
    final targetLanguage = ref.watch(selectedTargetLanguageProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Real-Time Translation'),
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildLanguageSelectors(languagesAsync, sourceLanguage, targetLanguage),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    children: [
                      _buildStatusTile(context, translationState),
                      const SizedBox(height: 12),
                      _buildSpeakerCard(context, translationState),
                      const SizedBox(height: 12),
                      SubtitlesPanel(subtitles: translationState.subtitles),
                      const SizedBox(height: 12),
                      _buildResultCard(context, translationState),
                      const SizedBox(height: 12),
                      _buildTextTranslateCard(context, translationState, translationNotifier, sourceLanguage, targetLanguage),
                      const SizedBox(height: 12),
                      _buildActionButtons(context, translationState, translationNotifier, sourceLanguage, targetLanguage),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (translationState.isLoading) const LoadingOverlay(message: 'Translating voice...'),
        ],
      ),
    );
  }

  Widget _buildLanguageSelectors(AsyncValue<List<LanguageModel>> languagesAsync, String sourceLanguage, String targetLanguage) {
    return languagesAsync.when(
      data: (languages) {
        return Row(
          children: [
            Expanded(
              child: LanguagePickerField(
                label: 'From',
                languages: languages,
                selectedCode: sourceLanguage,
                onChanged: (code) => ref.read(selectedSourceLanguageProvider.notifier).state = code,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: LanguagePickerField(
                label: 'To',
                languages: languages,
                selectedCode: targetLanguage,
                onChanged: (code) => ref.read(selectedTargetLanguageProvider.notifier).state = code,
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => const Text('Unable to load languages'),
    );
  }

  Widget _buildStatusTile(BuildContext context, TranslationState state) {
    return Card(
      child: ListTile(
        title: Text('Live translation', style: Theme.of(context).textTheme.titleLarge),
        subtitle: Text(state.connectedToWebSocket ? 'Streaming over WebSocket' : 'Using REST fallback', style: Theme.of(context).textTheme.bodyMedium),
        leading: Icon(state.connectedToWebSocket ? Icons.cloud_done : Icons.sync_problem, color: Theme.of(context).colorScheme.primary),
      ),
    );
  }

  Widget _buildSpeakerCard(BuildContext context, TranslationState state) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current audio', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Source', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(state.sourceText.isNotEmpty ? state.sourceText : 'Speak into the microphone to begin.', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 12),
            Text('Translation', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(state.translatedText.isNotEmpty ? state.translatedText : 'No translation yet.', style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(BuildContext context, TranslationState state) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Translated voice', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Playback will start automatically once translation is ready.'),
            const SizedBox(height: 8),
            if (state.error.isNotEmpty) ErrorBanner(message: state.error),
            if (state.translatedText.isNotEmpty) Text(state.translatedText, style: Theme.of(context).textTheme.bodyLarge),
            if (state.isPlaying) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
              const SizedBox(height: 4),
              Text('Playing translated audio...', style: Theme.of(context).textTheme.bodySmall),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildTextTranslateCard(
    BuildContext context,
    TranslationState state,
    TranslationNotifier translationNotifier,
    String sourceLanguage,
    String targetLanguage,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              kIsWeb ? 'Text translation (recommended on web)' : 'Text translation',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _textController,
              maxLines: 3,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Type text to translate...',
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.translate),
              label: const Text('Translate text'),
              onPressed: state.isLoading
                  ? null
                  : () => translationNotifier.translateTextInput(
                        text: _textController.text,
                        sourceLanguage: sourceLanguage,
                        targetLanguage: targetLanguage,
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    TranslationState state,
    dynamic translationNotifier,
    String sourceLanguage,
    String targetLanguage,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!kIsWeb)
          ElevatedButton.icon(
            icon: Icon(state.isRecording ? Icons.stop : Icons.mic),
            label: Text(state.isRecording ? 'Stop recording' : 'Record audio'),
            onPressed: () async {
              if (state.isRecording) {
                await translationNotifier.stopRecording(sourceLanguage: sourceLanguage, targetLanguage: targetLanguage);
              } else {
                await translationNotifier.startRecording();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: state.isRecording ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary,
            ),
          ),
        if (!kIsWeb) const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.subtitles),
          label: const Text('Show live subtitles'),
          onPressed: () {},
        ),
      ],
    );
  }
}
