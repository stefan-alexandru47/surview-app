import 'package:flutter_dashboard/model/history_entry.dart';

class HistoryService {
  static final HistoryService _instance = HistoryService._internal();
  factory HistoryService() => _instance;
  HistoryService._internal();

  final List<HistoryEntry> _historyEntries = [];

  List<HistoryEntry> get historyEntries => List.unmodifiable(_historyEntries);

  void addHistoryEntry(HistoryEntry entry) {
    _historyEntries.insert(0, entry); // Add to beginning for newest first
  }

  void clearHistory() {
    _historyEntries.clear();
  }
}