import '../../data/models/note.dart';
import '../../data/models/user_preferences.dart';

/// Pinned notes first (most recently pinned first), then the rest by
/// last-modified or creation time, newest first. Ties are broken by id so
/// the order is always stable.
List<Note> sortNotes(Iterable<Note> notes, NoteSortBy sortBy) {
  final list = notes.toList();
  list.sort((a, b) {
    if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
    if (a.pinned && b.pinned) {
      final pa = a.pinnedAt ?? a.updatedAt;
      final pb = b.pinnedAt ?? b.updatedAt;
      final c = pb.compareTo(pa);
      if (c != 0) return c;
    }
    final ta = sortBy == NoteSortBy.updated ? a.updatedAt : a.createdAt;
    final tb = sortBy == NoteSortBy.updated ? b.updatedAt : b.createdAt;
    final c = tb.compareTo(ta);
    return c != 0 ? c : a.id.compareTo(b.id);
  });
  return list;
}

/// Keyword search in title and content (content of locked notes is never
/// searched) + label filter (a note matches if it has any selected label).
List<Note> filterNotes(
  Iterable<Note> notes, {
  String query = '',
  Set<String> labelIds = const {},
}) {
  final terms = query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList();
  return notes.where((n) {
    if (labelIds.isNotEmpty && !n.labelIds.any(labelIds.contains)) return false;
    if (terms.isEmpty) return true;
    final haystack =
        '${n.title}\n${n.isLocked ? '' : n.content}'.toLowerCase();
    return terms.every(haystack.contains);
  }).toList();
}
