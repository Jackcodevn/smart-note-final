import 'package:flutter_test/flutter_test.dart';
import 'package:smart_notes/core/router/app_router.dart';
import 'package:smart_notes/core/utils/note_query.dart';
import 'package:smart_notes/data/models/note.dart';
import 'package:smart_notes/data/models/user_preferences.dart';

Note note(String id,
    {String title = '',
    String content = '',
    bool pinned = false,
    DateTime? pinnedAt,
    required DateTime created,
    required DateTime updated,
    bool locked = false,
    List<String> labels = const []}) =>
    Note(
      id: id,
      ownerId: 'u',
      title: title,
      content: content,
      pinned: pinned,
      pinnedAt: pinnedAt,
      isLocked: locked,
      createdAt: created,
      updatedAt: updated,
      labelIds: labels,
    );

void main() {
  final t0 = DateTime(2026, 12, 1);

  group('sortNotes', () {
    test('pinned notes come first, ordered by most recent pin time', () {
      final notes = [
        note('a', created: t0, updated: t0.add(const Duration(days: 5))),
        note('b', pinned: true, pinnedAt: t0.add(const Duration(hours: 1)), created: t0, updated: t0),
        note('c', pinned: true, pinnedAt: t0.add(const Duration(hours: 3)), created: t0, updated: t0),
      ];
      expect(sortNotes(notes, NoteSortBy.updated).map((n) => n.id), ['c', 'b', 'a']);
    });

    test('unpinned notes follow the selected time, newest first', () {
      final notes = [
        note('old-created', created: t0, updated: t0.add(const Duration(days: 9))),
        note('new-created', created: t0.add(const Duration(days: 2)), updated: t0.add(const Duration(days: 2))),
      ];
      expect(sortNotes(notes, NoteSortBy.updated).first.id, 'old-created');
      expect(sortNotes(notes, NoteSortBy.created).first.id, 'new-created');
    });
  });

  group('filterNotes', () {
    final notes = [
      note('1', title: 'Shopping list', content: 'milk eggs', created: t0, updated: t0, labels: ['home']),
      note('2', title: 'Exam', content: 'Flutter widgets chapter', created: t0, updated: t0, labels: ['school']),
      note('3', title: 'Bank', content: 'secret milk code', locked: true, created: t0, updated: t0),
    ];

    test('matches keywords in title or content, case-insensitively', () {
      expect(filterNotes(notes, query: 'FLUTTER').map((n) => n.id), ['2']);
      expect(filterNotes(notes, query: 'shopping').map((n) => n.id), ['1']);
    });

    test('never searches the content of protected notes', () {
      expect(filterNotes(notes, query: 'milk').map((n) => n.id), ['1']);
      expect(filterNotes(notes, query: 'bank').map((n) => n.id), ['3']);
    });

    test('filters by any selected label', () {
      expect(filterNotes(notes, labelIds: {'school'}).map((n) => n.id), ['2']);
      expect(filterNotes(notes, labelIds: {'school', 'home'}).length, 2);
    });
  });

  group('authRedirect', () {
    test('sends signed-out users to login but keeps public screens open', () {
      expect(authRedirect(loggedIn: false, uri: Uri.parse('/')), '/login');
      expect(authRedirect(loggedIn: false, uri: Uri.parse('/settings')), '/login?from=%2Fsettings');
      expect(authRedirect(loggedIn: false, uri: Uri.parse('/forgot-password')), isNull);
      expect(authRedirect(loggedIn: false, uri: Uri.parse('/reset-password')), isNull);
    });

    test('sends signed-in users away from login to where they came from', () {
      expect(authRedirect(loggedIn: true, uri: Uri.parse('/login')), '/');
      expect(authRedirect(loggedIn: true, uri: Uri.parse('/login?from=%2Fshared')), '/shared');
      expect(authRedirect(loggedIn: true, uri: Uri.parse('/shared')), isNull);
    });
  });
}
