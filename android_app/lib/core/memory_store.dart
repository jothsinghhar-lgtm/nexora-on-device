class MemoryEntry {
  final String id;
  final String content;
  final DateTime createdAt;

  const MemoryEntry({
    required this.id,
    required this.content,
    required this.createdAt,
  });
}

/// Local-first NEXORA Memory store (offline capable, user-controlled).
class NexoraMemoryStore {
  final List<MemoryEntry> _entries = [];

  List<MemoryEntry> get entries => List.unmodifiable(_entries);

  void remember(String id, String content) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;
    _entries.removeWhere((e) => e.id == id);
    _entries.add(MemoryEntry(id: id, content: trimmed, createdAt: DateTime.now()));
  }

  List<MemoryEntry> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return entries;
    return _entries.where((e) => e.content.toLowerCase().contains(q)).toList();
  }

  void forget(String id) => _entries.removeWhere((e) => e.id == id);

  void clearAll() => _entries.clear();
}
