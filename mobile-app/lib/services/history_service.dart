import 'package:hive_flutter/hive_flutter.dart';
import 'package:translation_earbuds/models/translation_history_item.dart';

class HistoryService {
  static const String boxName = 'translation_history';
  Box? _historyBox;

  Future<void> init() async {
    _historyBox ??= await Hive.openBox(boxName);
  }

  Future<List<TranslationHistoryItem>> fetchHistory() async {
    await init();
    final items = _historyBox!.values.map((item) {
      return TranslationHistoryItem.fromJson(Map<String, dynamic>.from(item as Map));
    }).toList();
    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }

  Future<void> saveSession(TranslationHistoryItem item) async {
    await init();
    await _historyBox!.put(item.id, item.toJson());
  }

  Future<void> clearHistory() async {
    await init();
    await _historyBox!.clear();
  }
}
