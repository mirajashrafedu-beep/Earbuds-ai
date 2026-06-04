import 'package:flutter/material.dart';
import 'package:translation_earbuds/models/language_model.dart';

class LanguagePickerField extends StatelessWidget {
  final String label;
  final List<LanguageModel> languages;
  final String selectedCode;
  final ValueChanged<String> onChanged;

  const LanguagePickerField({
    super.key,
    required this.label,
    required this.languages,
    required this.selectedCode,
    required this.onChanged,
  });

  LanguageModel? get _selected {
    for (final language in languages) {
      if (language.code == selectedCode) return language;
    }
    return languages.isNotEmpty ? languages.first : null;
  }

  Future<void> _openPicker(BuildContext context) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _LanguageSearchSheet(
        title: label,
        languages: languages,
        selectedCode: selectedCode,
      ),
    );
    if (picked != null) {
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _openPicker(context),
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              suffixIcon: Icon(Icons.arrow_drop_down),
            ),
            child: Text(selected?.name ?? 'Select language'),
          ),
        ),
      ],
    );
  }
}

class _LanguageSearchSheet extends StatefulWidget {
  final String title;
  final List<LanguageModel> languages;
  final String selectedCode;

  const _LanguageSearchSheet({
    required this.title,
    required this.languages,
    required this.selectedCode,
  });

  @override
  State<_LanguageSearchSheet> createState() => _LanguageSearchSheetState();
}

class _LanguageSearchSheetState extends State<_LanguageSearchSheet> {
  String _query = '';

  List<LanguageModel> get _filtered {
    if (_query.trim().isEmpty) return widget.languages;
    final q = _query.toLowerCase();
    return widget.languages
        .where((l) => l.name.toLowerCase().contains(q) || l.code.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Material(
          child: Column(
            children: [
              const SizedBox(height: 12),
              Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Search ${widget.languages.length}+ languages...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(child: Text('No languages found'))
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final language = filtered[index];
                          final isSelected = language.code == widget.selectedCode;
                          return ListTile(
                            title: Text(language.name),
                            subtitle: Text(language.code),
                            trailing: isSelected ? const Icon(Icons.check, color: Colors.green) : null,
                            onTap: () => Navigator.pop(context, language.code),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
