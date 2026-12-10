import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_notes/ui/widgets/banners.dart';

Widget host(Widget child) => MaterialApp(home: Scaffold(body: Column(children: [child])));

void main() {
  testWidgets('unverified banner is shown until the account is verified', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(host(UnverifiedBanner(verified: false, onVerify: () => pressed++)));
    expect(find.textContaining('not verified'), findsOneWidget);
    await tester.tap(find.text('Verify now'));
    expect(pressed, 1);

    await tester.pumpWidget(host(UnverifiedBanner(verified: true, onVerify: () {})));
    expect(find.textContaining('not verified'), findsNothing);
  });

  testWidgets('sync banner communicates offline, pending and failure states', (tester) async {
    await tester.pumpWidget(host(const SyncBanner(online: false, pending: 2, failed: 0, syncing: false)));
    expect(find.textContaining('You are offline. 2 change(s)'), findsOneWidget);

    var retried = false;
    await tester.pumpWidget(host(SyncBanner(
        online: true, pending: 1, failed: 1, syncing: false, error: 'Server error', onRetry: () => retried = true)));
    expect(find.textContaining('Sync problem: Server error'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);

    await tester.pumpWidget(host(const SyncBanner(online: true, pending: 0, failed: 0, syncing: false)));
    expect(find.byType(Text), findsNothing);
  });
}
