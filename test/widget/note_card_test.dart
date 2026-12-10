import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_notes/data/models/label.dart';
import 'package:smart_notes/data/models/note.dart';
import 'package:smart_notes/ui/widgets/note_card.dart';

Widget host(Widget child) => MaterialApp(
      home: Scaffold(body: Center(child: SizedBox(width: 260, height: 300, child: child))),
    );

void main() {
  final now = DateTime(2026, 12, 8, 10);

  testWidgets('shows pinned, shared and protected indicators together', (tester) async {
    var tapped = false;
    final note = Note(
      id: '1',
      ownerId: 'u',
      title: 'Bank details',
      content: 'PIN 1234',
      pinned: true,
      isLocked: true,
      shareCount: 2,
      createdAt: now,
      updatedAt: now,
    );
    await tester.pumpWidget(host(NoteCard(note: note, labels: const [], onTap: () => tapped = true)));

    expect(find.byTooltip('Pinned'), findsOneWidget);
    expect(find.byTooltip('Shared with others'), findsOneWidget);
    expect(find.byTooltip('Password protected'), findsOneWidget);
    expect(find.text('PIN 1234'), findsNothing, reason: 'protected content must never be shown');
    expect(find.text('Protected content'), findsOneWidget);

    await tester.tap(find.text('Bank details'));
    expect(tapped, isTrue);
  });

  testWidgets('a view-only shared note shows who shared it and its sync state', (tester) async {
    final note = Note(
      id: '2',
      ownerId: 'other',
      title: 'Team plan',
      content: 'Sprint goals',
      sharedPermission: 'read',
      sharedByName: 'Alice',
      syncState: SyncState.pending,
      createdAt: now,
      updatedAt: now,
    );
    await tester.pumpWidget(host(NoteCard(note: note, labels: const [], onTap: () {}, listMode: true)));

    expect(find.byTooltip('Shared with you'), findsOneWidget);
    expect(find.byTooltip('View only'), findsOneWidget);
    expect(find.byTooltip('Waiting to sync'), findsOneWidget);
    expect(find.text('Shared by Alice'), findsOneWidget);
    expect(find.text('Sprint goals'), findsOneWidget);
  });

  testWidgets('shows only the labels attached to the note', (tester) async {
    final note = Note(id: '3', ownerId: 'u', title: 'Labelled', createdAt: now, updatedAt: now, labelIds: const ['a']);
    await tester.pumpWidget(host(NoteCard(
      note: note,
      labels: const [Label(id: 'a', name: 'Work'), Label(id: 'b', name: 'Home')],
      onTap: () {},
    )));
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
    expect(find.byTooltip('Pinned'), findsNothing);
  });
}
