import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/translation_provider.dart';

class TranslationScreen extends StatefulWidget {
  @override
  _TranslationScreenState createState() => _TranslationScreenState();
}

class _TranslationScreenState extends State<TranslationScreen> {
  String source = 'en';
  String target = 'hi';
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TranslationProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text('Text Translation')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: source,
                    decoration: InputDecoration(labelText: 'Source'),
                    items: provider.supportedLanguages
                        .map((lang) => DropdownMenuItem<String>(
                              value: lang['code'],
                              child: Text(lang['name']!),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => source = value);
                    },
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: target,
                    decoration: InputDecoration(labelText: 'Target'),
                    items: provider.supportedLanguages
                        .map((lang) => DropdownMenuItem<String>(
                              value: lang['code'],
                              child: Text(lang['name']!),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => target = value);
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _textController,
              maxLines: 5,
              minLines: 3,
              decoration: InputDecoration(
                labelText: 'Enter text',
                hintText: 'Type text to translate into Hindi',
                border: OutlineInputBorder(),
              ),
              onChanged: provider.updateInputText,
            ),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: provider.isLoading
                    ? null
                    : () async {
                        await provider.translateText(
                          text: _textController.text,
                          source: source,
                          target: target,
                        );
                      },
                child: provider.isLoading
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                              strokeWidth: 2.5,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('Translating...'),
                        ],
                      )
                    : Text('Translate'),
              ),
            ),
            SizedBox(height: 12),
            if (provider.errorMessage.isNotEmpty)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  provider.errorMessage,
                  style: TextStyle(color: Colors.red.shade800),
                ),
              ),
            SizedBox(height: 12),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: provider.translatedText.isEmpty
                    ? Center(
                        child: Text(
                          'Translated text will appear here',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      )
                    : SingleChildScrollView(
                        child: Text(
                          provider.translatedText,
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
              ),
            ),
            SizedBox(height: 12),
            if (provider.translatedText.isNotEmpty)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    provider.addToHistory(
                      _textController.text,
                      provider.translatedText,
                      source,
                      target,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Saved translation to history')),
                    );
                  },
                  child: Text('Save result'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
