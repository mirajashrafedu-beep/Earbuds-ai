import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:translation_earbuds/models/translation_history_item.dart';
import 'package:translation_earbuds/services/history_service.dart';

final historyServiceProvider = Provider<HistoryService>((ref) {
  return HistoryService();
});

final historyListProvider = FutureProvider<List<TranslationHistoryItem>>((ref) async {
  final service = ref.read(historyServiceProvider);
  return service.fetchHistory();
});
